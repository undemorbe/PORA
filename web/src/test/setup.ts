import { afterEach, vi } from 'vitest';

// В jsdom нет matchMedia, ResizeObserver, scrollIntoView и dialog.showModal.
window.matchMedia ??= ((query: string) => ({
  matches: false, media: query, addEventListener: () => undefined, removeEventListener: () => undefined,
})) as unknown as typeof window.matchMedia;
window.ResizeObserver ??= class { observe() {} unobserve() {} disconnect() {} };
Element.prototype.scrollIntoView ??= () => {};
HTMLDialogElement.prototype.showModal ??= function (this: HTMLDialogElement) { this.open = true; };
HTMLDialogElement.prototype.close ??= function (this: HTMLDialogElement) { this.open = false; };

window.scrollTo = () => undefined;
// Холста в jsdom нет: ведём себя как браузер без WebGL.
HTMLCanvasElement.prototype.getContext = () => null;

afterEach(() => {
  localStorage.clear();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});
