/** Новогодний вид сайта: с 1 декабря до конца февраля по часам посетителя. */
export const isWinter = (date: Date = new Date()): boolean => [11, 0, 1].includes(date.getMonth());
