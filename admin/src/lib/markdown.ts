const SAFE_URL_RE = /^(https?:\/\/|mailto:|pora:\/\/)/i;

function escapeHtml(src: string): string {
  return src
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function formatInline(escaped: string): string {
  let out = escaped.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_, label: string, url: string) => {
    const cleanUrl = url.replace(/&amp;/g, '&');
    if (!SAFE_URL_RE.test(cleanUrl)) return label;
    return `<a href="${escapeHtml(cleanUrl)}" target="_blank" rel="noopener noreferrer">${label}</a>`;
  });
  out = out.replace(/`([^`\n]+?)`/g, '<code>$1</code>');
  out = out.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
  out = out.replace(/\*([^*\n]+?)\*/g, '<em>$1</em>');
  return out;
}

/** Безопасный предпросмотр Markdown в админке (экранирует HTML до разбора). */
export function renderMarkdown(src: string): string {
  const lines = src.replace(/\r\n/g, '\n').replace(/\r/g, '\n').split('\n');
  const parts: string[] = [];
  let para: string[] = [];
  let inList = false;

  const flushPara = () => {
    if (!para.length) return;
    parts.push(`<p>${para.map((l) => formatInline(escapeHtml(l))).join('<br>')}</p>`);
    para = [];
  };
  const closeList = () => {
    if (!inList) return;
    parts.push('</ul>');
    inList = false;
  };

  for (const raw of lines) {
    const line = raw.trim();
    if (!line) {
      flushPara();
      closeList();
      continue;
    }
    if (line.startsWith('### ')) {
      flushPara();
      closeList();
      parts.push(`<h3>${formatInline(escapeHtml(line.slice(4)))}</h3>`);
      continue;
    }
    if (line.startsWith('## ')) {
      flushPara();
      closeList();
      parts.push(`<h2>${formatInline(escapeHtml(line.slice(3)))}</h2>`);
      continue;
    }
    if (line.startsWith('# ')) {
      flushPara();
      closeList();
      parts.push(`<h1>${formatInline(escapeHtml(line.slice(2)))}</h1>`);
      continue;
    }
    if (line.startsWith('> ')) {
      flushPara();
      closeList();
      parts.push(`<blockquote>${formatInline(escapeHtml(line.slice(2).trim()))}</blockquote>`);
      continue;
    }
    if (line.startsWith('- ') || line.startsWith('* ')) {
      flushPara();
      if (!inList) {
        parts.push('<ul>');
        inList = true;
      }
      parts.push(`<li>${formatInline(escapeHtml(line.slice(2).trim()))}</li>`);
      continue;
    }
    closeList();
    para.push(line);
  }

  flushPara();
  closeList();
  return parts.join('');
}

export function stripMarkdown(src: string): string {
  return src
    .replace(/\r\n/g, '\n')
    .split('\n')
    .map((l) =>
      l
        .trim()
        .replace(/^(#{1,3}|[-*>])\s+/, '')
        .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, '$1')
        .replace(/`([^`\n]+?)`/g, '$1')
        .replace(/\*\*(.+?)\*\*/g, '$1')
        .replace(/\*([^*\n]+?)\*/g, '$1'),
    )
    .join('\n')
    .trim();
}
