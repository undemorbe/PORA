/** Один список: загрузка, отметки «куплено» и живые обновления. */
import { computed, onScopeDispose, ref } from 'vue';
import { isNotice, onSocketMessage } from '../api/socket';
import { pora } from '../api/pora';
import type { Item } from '../api/types';
import { useUsage } from '../stores/usage';
import { showError } from '../ui/feedback';
import { flattenList } from './shopping';

const RELOAD_DELAY = 400;

export function useList(id: string) {
  const usage = useUsage();
  const name = ref('');
  const items = ref<Item[]>([]);
  const loaded = ref(false);
  const error = ref<unknown>(null);
  const toBuy = computed(() => items.value.filter((i) => !i.checked));
  const bought = computed(() => items.value.filter((i) => i.checked));

  /** Отметки, которые ещё не подтвердил сервер: важнее ответа со старым состоянием. */
  const pending = new Map<string, boolean>();
  let changes = 0;
  let timer: ReturnType<typeof setTimeout> | undefined;

  async function load(): Promise<void> {
    const started = changes;
    try {
      const list = await pora.list(id);
      // Пока ответ шёл, список изменили здесь: ответ мог устареть, берём новый.
      if (started !== changes) return reloadSoon();
      name.value = list.name;
      items.value = flattenList(list);
      loaded.value = true;
      error.value = null;
    } catch (e) {
      error.value = e;
    }
  }

  function reloadSoon(): void {
    clearTimeout(timer);
    timer = setTimeout(() => {
      if (pending.size) reloadSoon();
      else void load();
    }, RELOAD_DELAY);
  }

  const mark = (item: string, checked: boolean) => {
    changes++;
    items.value = items.value.map((i) => (i.id === item ? { ...i, checked } : i));
  };

  async function setBought(item: Item, checked: boolean): Promise<boolean> {
    if (pending.has(item.id)) return false;
    pending.set(item.id, checked);
    mark(item.id, checked);
    try {
      await pora.setBought(item.id, checked);
      if (checked) usage.record('bought', { bought: item.name });
      return true;
    } catch (e) {
      mark(item.id, !checked);
      showError(e, 'changeFailed', () => setBought(item, checked));
      return false;
    } finally {
      pending.delete(item.id);
    }
  }

  const offSocket = onSocketMessage((message) => {
    if (!isNotice(message) && message['list-id'] === id) reloadSoon();
  });
  const onFocus = () => {
    if (!document.hidden) reloadSoon();
  };
  document.addEventListener('visibilitychange', onFocus);
  onScopeDispose(() => {
    offSocket();
    clearTimeout(timer);
    document.removeEventListener('visibilitychange', onFocus);
  });
  void load();

  return { name, items, toBuy, bought, loaded, error, load, setBought };
}
