/** Копирование и системное окно «Поделиться». */
import { t } from '../i18n';
import { showToast } from './feedback';

export async function copyText(text: string): Promise<void> {
  try {
    await navigator.clipboard.writeText(text);
    showToast(t('householdCopyCode'), 'success');
  } catch {
    showToast(text);
  }
}

/** Где окна «Поделиться» нет, копирует `fallback`. */
export async function shareOrCopy(data: ShareData, fallback: string): Promise<void> {
  if (!navigator.share) return copyText(fallback);
  await navigator.share(data).catch((e: Error) => (e.name === 'AbortError' ? undefined : copyText(fallback)));
}
