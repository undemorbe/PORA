/** Зимний вид сайта: с 1 декабря по 31 января по часам посетителя. */
export const isWinter = (date: Date = new Date()): boolean => date.getMonth() === 11 || date.getMonth() === 0;
