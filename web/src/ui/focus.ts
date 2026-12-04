/** Фокус при появлении: атрибут autofocus не срабатывает при переходах внутри сайта. */
export const vFocus = { mounted: (el: HTMLElement, { value }: { value?: boolean }) => void (value !== false && el.focus()) };
