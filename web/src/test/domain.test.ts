// @ts-expect-error скрипт без типов
import { hashFiles, sourceFiles } from '../../engine/sync.mjs';
import sources from '../generated/sources.json';
import { formatPhone, parseDestination } from '../domain/destination';
import { parseMarkdown } from '../domain/markdown';
import { flattenList, itemBody, postpone, quantityStep, shopOrder } from '../domain/shopping';
import { nextPath } from '../router';
import { canDelete, canLeave, toGroups } from '../stores/groups';
import { daysSinceBought, dueSoon } from '../stores/statistics';
import { item } from './helpers';

it('общее с приложением собрано из текущих файлов (иначе: npm run sync)', () => {
  expect(hashFiles(sourceFiles())).toBe(sources.hash);
});

describe('вход', () => {
  it('форматирует телефон и проверяет адрес', () => {
    expect(formatPhone('89001234567')).toBe('+7 900 123-45-67');
    expect(formatPhone('+7900')).toBe('+7 900');
    expect(formatPhone('+49 30 123456')).toBe('+49 30 123456');
    expect(formatPhone('+81312345678')).toBe('+81312345678');
    expect(parseDestination('8 (900) 123-45-67')).toBe('+79001234567');
    expect(parseDestination(' a@b.ru ')).toBe('a@b.ru');
    expect(parseDestination('a@b')).toBeNull();
    expect(parseDestination('12345')).toBeNull();
  });

  it('после входа ведёт только на этот сайт', () => {
    expect(nextPath({ query: { next: '/lists/1?a=b' } })).toBe('/lists/1?a=b');
    for (const next of ['//evil.test', '/\\evil.test', 'https://evil.test', 'javascript:alert(1)', null]) {
      expect(nextPath({ query: { next } })).toBe('/');
    }
  });
});

describe('список', () => {
  it('сначала то, что осталось купить; отложенное — в конец', () => {
    const list = flattenList({ id: 'l', name: '', sections: [{ name: 'А', items: [item('1', { checked: true, section: '' }), item('2')] }, { name: 'Б', items: null }, { name: 'В', items: [item('3')] }] });
    expect(list.map((i) => i.id)).toEqual(['2', '3', '1']);
    expect(list[2]!.section).toBe('А');
    const later = postpone(postpone([], '2'), '3');
    expect(shopOrder(list, later).map((i) => i.id)).toEqual(['1', '2', '3']);
    expect(shopOrder([item('3')], postpone(later, '2')).map((i) => i.id)).toEqual(['3']);
  });

  it('правка товара отправляет все поля', () => {
    expect(itemBody(item('1', { quantity: 0, unit: '', checked: true, 'remind-every-days': 0 }))).toEqual({
      name: 'Товар 1', section: 'Разное', quantity: 1, unit: 'шт', priority: 1, urgent: false, checked: true, 'remind-every-days': null,
    });
    expect([quantityStep('г'), quantityStep('шт')]).toEqual([100, 1]);
  });
});

it('права на список: общий удаляет владелец, остальные выходят', () => {
  const me = { id: 'me', name: 'Я' };
  const [shared, personal] = toGroups(
    [{ id: 'f', name: '', owner: me, members: [{ id: 'x', name: 'Он' }], lists: [{ id: 's', name: 'Общий', sections: null, items: [] }] }],
    [{ id: 'p', name: 'Личный', sections: null }],
  );
  expect(shared!.members.map((m) => m.id)).toEqual(['me', 'x']);
  expect([canDelete(shared!, 'me'), canLeave(shared!, 'me'), canDelete(shared!, 'x'), canLeave(shared!, 'x')]).toEqual([true, false, false, true]);
  expect([canDelete(personal!, 'me'), canLeave(personal!, 'me'), canDelete(shared!, undefined)]).toEqual([true, false, false]);
});

it('находит, что пора докупить', () => {
  const product = (name: string, day: number, every = 10) => ({ name, quantity: 1, 'how-often-ends': every, 'current-day': day });
  expect(dueSoon([product('а', 0.7), product('б', 0.8), product('в', 1.2), product('г', 2, 0)]).map((p) => p.name)).toEqual(['в', 'б']);
  expect([daysSinceBought(product('а', 0.75)), daysSinceBought(product('а', 1, 0))]).toEqual([7, null]);
});

it('разметка ответов AI не превращается в HTML', () => {
  const blocks = parseMarkdown('## Суп\n\n1. **Лук** и `соль`\n- <img src=x onerror=alert(1)>\n| а | б |\n|---|---|\nстрока\nещё');
  expect(blocks.map((b) => [b.type, b.marker])).toEqual([['h', undefined], ['li', '1.'], ['li', '•'], ['li', '•'], ['p', undefined]]);
  expect(blocks[1]!.spans).toEqual([{ tag: 'strong', text: 'Лук' }, { tag: 'span', text: ' и ' }, { tag: 'code', text: 'соль' }]);
  expect(blocks[2]!.spans).toEqual([{ tag: 'span', text: '<img src=x onerror=alert(1)>' }]);
  expect(blocks[4]!.spans.map((s) => s.text).join('')).toBe('строка\nещё');
});
