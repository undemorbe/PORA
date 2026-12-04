/** Мини-разбор ICU-сообщений из ARB: {имя}, plural и select. */

export type Params = Record<string, string | number | boolean>;

/** Индекс закрывающей скобки для открывающей в позиции start. */
function closing(text: string, start: number): number {
  let depth = 0;
  for (let i = start; i < text.length; i++) {
    if (text[i] === '{') depth++;
    else if (text[i] === '}' && --depth === 0) return i;
  }
  return -1;
}

function branches(text: string): Map<string, string> {
  const result = new Map<string, string>();
  for (let i = 0; i < text.length; ) {
    const open = text.indexOf('{', i);
    const end = open < 0 ? -1 : closing(text, open);
    if (end < 0) break;
    result.set(text.slice(i, open).trim(), text.slice(open + 1, end));
    i = end + 1;
  }
  return result;
}

export function formatMessage(message: string, params: Params, locale: string): string {
  let out = '';
  for (let i = 0; i < message.length; ) {
    const open = message.indexOf('{', i);
    const end = open < 0 ? -1 : closing(message, open);
    if (end < 0) return out + message.slice(i);
    out += message.slice(i, open) + formatArgument(message.slice(open + 1, end), params, locale);
    i = end + 1;
  }
  return out;
}

function formatArgument(text: string, params: Params, locale: string): string {
  const match = /^\s*(\w+)\s*(?:,\s*(plural|select)\s*,([\s\S]*))?$/.exec(text);
  if (!match) return `{${text}}`;
  const [, name, kind, body] = match;
  const value = params[name!] ?? '';
  if (!kind) return String(value);
  const options = branches(body!);
  const key = kind === 'plural' ? new Intl.PluralRules(locale).select(Number(value)) : String(value);
  const chosen = options.get(`=${value}`) ?? options.get(key) ?? options.get('other') ?? '';
  return formatMessage(chosen, params, locale);
}
