/** Простая разметка ответов AI. Ссылки и HTML остаются текстом. */

export interface Span {
  text: string;
  tag: 'span' | 'strong' | 'em' | 'code';
}

export interface Block {
  type: 'p' | 'h' | 'li';
  /** Номер или «•» для пункта списка. */
  marker?: string;
  spans: Span[];
}

const INLINE = /\*\*(.+?)\*\*|__(.+?)__|\*([^\s*][^*]*)\*|`([^`]+)`/g;

function inline(text: string): Span[] {
  const spans: Span[] = [];
  let at = 0;
  for (const match of text.matchAll(INLINE)) {
    if (match.index > at) spans.push({ tag: 'span', text: text.slice(at, match.index) });
    const bold = match[1] ?? match[2];
    if (bold !== undefined) spans.push({ tag: 'strong', text: bold });
    else if (match[3] !== undefined) spans.push({ tag: 'em', text: match[3] });
    else spans.push({ tag: 'code', text: match[4]! });
    at = match.index + match[0].length;
  }
  if (at < text.length) spans.push({ tag: 'span', text: text.slice(at) });
  return spans;
}

export function parseMarkdown(source: string): Block[] {
  const blocks: Block[] = [];
  let paragraph = false;
  for (const raw of source.split('\n')) {
    const line = raw.trim();
    // Пустые строки, линии и разделители таблиц только разбивают текст.
    if (!line || /^[-*_|:\s]{3,}$/.test(line)) {
      paragraph = false;
      continue;
    }
    const heading = /^#{1,6}\s+(.+)$/.exec(line);
    const item = /^(?:([-*•])|(\d+)[.)])\s+(.+)$/.exec(line);
    const row = /^\|(.+)\|$/.exec(line);
    if (heading) blocks.push({ type: 'h', spans: inline(heading[1]!) });
    else if (item) blocks.push({ type: 'li', marker: item[2] ? `${item[2]}.` : '•', spans: inline(item[3]!) });
    else if (row) blocks.push({ type: 'li', marker: '•', spans: inline(row[1]!.split('|').map((c) => c.trim()).filter(Boolean).join(' — ')) });
    else if (paragraph) blocks.at(-1)!.spans.push({ tag: 'span', text: '\n' }, ...inline(line));
    else blocks.push({ type: 'p', spans: inline(line) });
    paragraph = !heading && !item && !row;
  }
  return blocks;
}
