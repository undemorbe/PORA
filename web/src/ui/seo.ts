/** Динамические SEO-теги при переходах внутри SPA (canonical, robots, og:url). */
export const SITE_ORIGIN = 'https://pora.milo-studio.org';

export interface SeoRoute {
  path: string;
  name?: string | symbol | null;
  meta?: Record<PropertyKey, unknown>;
}

function setMeta(selector: string, attr: 'name' | 'property', key: string, content: string): void {
  let el = document.head.querySelector<HTMLMetaElement>(selector);
  if (!el) {
    el = document.createElement('meta');
    el.setAttribute(attr, key);
    document.head.appendChild(el);
  }
  el.setAttribute('content', content);
}

function setCanonical(href: string): void {
  let el = document.head.querySelector<HTMLLinkElement>('link[rel="canonical"]');
  if (!el) {
    el = document.createElement('link');
    el.setAttribute('rel', 'canonical');
    document.head.appendChild(el);
  }
  el.setAttribute('href', href);
}

export function syncRouteSeo(route: SeoRoute): void {
  const indexable = Boolean(route.meta?.indexable);
  const path = route.path === '/' ? '/about' : route.path;
  const canonical = `${SITE_ORIGIN}${path}`;

  setMeta('meta[name="robots"]', 'name', 'robots', indexable ? 'index, follow' : 'noindex, nofollow');
  setCanonical(canonical);
  setMeta('meta[property="og:url"]', 'property', 'og:url', canonical);
}

export function setPageSeoTitle(title: string): void {
  setMeta('meta[property="og:title"]', 'property', 'og:title', title);
  setMeta('meta[name="twitter:title"]', 'name', 'twitter:title', title);
}
