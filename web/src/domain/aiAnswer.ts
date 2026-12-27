/** Конец рассуждений: модель иногда теряет открывающий тег. */
const REASONING_END = /<\/(?:think|thinking|thought|reasoning)>/i;

/** Рассуждения, после которых ответа уже нет. */
const REASONING_START =
  /^(?:<(?:think|thinking|thought|reasoning)>|[\s*#_]*(?:here['’]s (?:a|my|the) )?(?:thinking|thought|reasoning) process\b[^\n:]{0,80}:)/i;

/**
 * Убирает рассуждения, которые модель написала прямо в ответе.
 * Пустая строка — ответа нет: до него модель не дошла.
 * Сервер делает то же самое; здесь это нужно запросам со своим ключом.
 */
export function cleanAnswer(content: string): string {
  const answer = (content.split(REASONING_END).at(-1) ?? '').trim();
  return REASONING_START.test(answer) ? '' : answer;
}
