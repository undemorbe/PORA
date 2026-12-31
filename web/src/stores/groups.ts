/** Все списки пользователя: личные и общие. */
import { defineStore } from 'pinia';
import { computed, ref, shallowRef } from 'vue';
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { Family, ItemPreview, ListInfo, Person } from '../api/types';
import { useUsage } from './usage';

export interface Group {
  id: string;
  name: string;
  items: ItemPreview[];
  /** undefined — личный список. */
  familyId?: string;
  ownerId?: string;
  members: Person[];
}

export function toGroups(families: Family[], personal: ListInfo[]): Group[] {
  const group = (list: ListInfo, family?: Family): Group => ({
    id: list.id,
    name: list.name,
    items: list.items ?? (list.sections ?? []).flatMap((s) => s.items ?? []),
    familyId: family?.id,
    ownerId: family?.owner.id,
    // Владельца сервер присылает отдельно от участников.
    members: family ? [family.owner, ...(family.members ?? []).filter((m) => m.id !== family.owner.id)] : [],
  });
  return [...families.flatMap((f) => (f.lists ?? []).map((l) => group(l, f))), ...personal.map((l) => group(l))];
}

/** Личный список удаляет хозяин, общий — только владелец семьи. */
export const canDelete = (group: Group, userId: string | undefined): boolean =>
  !group.familyId || (!!userId && group.ownerId === userId);

export const canLeave = (group: Group, userId: string | undefined): boolean =>
  !!group.familyId && !!userId && group.ownerId !== userId;

export const useGroups = defineStore('groups', () => {
  const groups = ref<Group[]>([]);
  const loaded = ref(false);
  /** Почему не загрузилось. */
  const problem = shallowRef<unknown>(null);
  const failed = computed(() => problem.value !== null);
  let request = 0;

  async function load(): Promise<void> {
    const current = ++request;
    try {
      const data = await pora.groups();
      if (current !== request) return;
      groups.value = toGroups(data.families ?? [], data['personal-lists'] ?? []);
      loaded.value = true;
      problem.value = null;
    } catch (e) {
      if (current === request) problem.value = e;
    }
  }

  /** Создаёт список и возвращает его id. Общий список живёт в своей семье. */
  async function create(name: string, shared: boolean): Promise<string> {
    const limit = await pora.subscription().catch(() => null);
    if (limit && limit['lists-limit'] !== null && limit['lists-used'] >= limit['lists-limit']) {
      throw new ApiError(403, 'LIST_LIMIT_REACHED', 'limit');
    }
    let listId: string;
    if (shared) {
      const family = await pora.createFamily(name);
      try {
        listId = (await pora.createList(name, family.id)).id;
      } catch (e) {
        await pora.deleteFamily(family.id).catch(() => undefined);
        throw e;
      }
    } else {
      listId = (await pora.createList(name)).id;
    }
    useUsage().record('lists-created');
    void load();
    return listId;
  }

  async function remove(group: Group): Promise<void> {
    await (group.familyId ? pora.deleteFamily(group.familyId) : pora.deleteList(group.id));
    groups.value = groups.value.filter((g) => g.id !== group.id);
  }

  async function leave(group: Group): Promise<void> {
    await pora.leaveFamily(group.familyId!);
    groups.value = groups.value.filter((g) => g.id !== group.id);
  }

  /** Вступает по коду и возвращает id появившегося списка, если он один. */
  async function join(code: string): Promise<string | undefined> {
    await load();
    const before = new Set(groups.value.map((g) => g.id));
    await pora.join(code);
    await load();
    return groups.value.find((g) => !before.has(g.id))?.id;
  }

  const find = (id: string) => groups.value.find((g) => g.id === id);

  function $reset(): void {
    request++;
    groups.value = [];
    loaded.value = false;
    problem.value = null;
  }

  return { groups, loaded, failed, problem, load, create, remove, leave, join, find, $reset };
});
