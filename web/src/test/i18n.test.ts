import { extra } from '../i18n/extra';
import { formatMessage } from '../i18n/icu';
import { locale, preferredLocale, quantityText, sectionName, setLocale, t } from '../i18n';

const files = import.meta.glob<{ default: Record<string, string> }>('../generated/locales/*.json', { eager: true });

describe('переводы', () => {
  it('понимает plural, select и вложенные скобки', () => {
    const days = '{n, plural, =0{нисколько} one{{n} день} few{{n} дня} other{{n} дней}}';
    expect([0, 1, 3, 5].map((n) => formatMessage(days, { n }, 'ru'))).toEqual(['нисколько', '1 день', '3 дня', '5 дней']);
    expect(formatMessage('Код {p, select, true{в Telegram} other{на почту}}', { p: 'true' }, 'ru')).toBe('Код в Telegram');
    expect(formatMessage('незакрытая {скобка', {}, 'ru')).toBe('незакрытая {скобка');
  });

  it('во всех языках одинаковые ключи', () => {
    const keys = Object.values(files).map((f) => Object.keys(f.default).filter((k) => k !== '@@locale').sort());
    expect(keys).toHaveLength(5);
    for (const list of keys) expect(list).toEqual(keys[0]);
    for (const own of Object.values(extra)) expect(Object.keys(own)).toEqual(Object.keys(extra.ru));
  });

  it('меняет язык и переводит единицы и разделы', async () => {
    await setLocale('en');
    expect(locale.value).toBe('en');
    expect(preferredLocale()).toBe('en');
    expect(quantityText(2, 'л')).toBe('2 l');
    expect(sectionName('Своё')).toBe('Своё');
    await setLocale('ru');
    expect(t('itemsLeft', { count: 3 })).toBe('осталось 3');
  });
});
