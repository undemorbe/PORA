import { existsSync, readFileSync } from 'node:fs';

// Мессенджеры не выполняют скрипты: теги должны быть в самом index.html.
const page = new DOMParser().parseFromString(readFileSync('index.html', 'utf8'), 'text/html');
const og = (name: string) => page.querySelector(`meta[property="og:${name}"]`)?.getAttribute('content') ?? '';

it('у ссылки на сайт есть заголовок, описание и картинка', () => {
  for (const name of ['type', 'site_name', 'title', 'description', 'locale', 'image:alt']) expect(og(name), name).not.toBe('');
  expect(page.querySelector('meta[name="twitter:card"]')?.getAttribute('content')).toBe('summary_large_image');
});

it('картинка указана полным адресом и лежит в сборке', () => {
  const image = new URL(og('image'));
  expect(image.origin).toBe(new URL(og('url')).origin);
  expect(image.protocol).toBe('https:');
  expect(existsSync(`public${image.pathname}`)).toBe(true);
});
