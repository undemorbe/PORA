import { flushPromises, mount } from '@vue/test-utils';
import { createPinia, setActivePinia } from 'pinia';
import { ApiError } from '../api/client';
import { addIngredients } from '../domain/addItems';
import { locales, setLocale, type Locale } from '../i18n';
import GroupsPage from '../pages/ListsPage.vue';
import ItemPage from '../pages/ItemPage.vue';
import JoinPage from '../pages/JoinPage.vue';
import PremiumPage from '../pages/PremiumPage.vue';
import ProfilePage from '../pages/ProfilePage.vue';
import RecipePage from '../pages/RecipePage.vue';
import WeekMenuPage from '../pages/WeekMenuPage.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import FeedbackLayer from '../ui/FeedbackLayer.vue';
import { aiFailure, failureLine, failureText, inviteFailure, loadFailure, recipeFailure } from '../ui/failure';
import { showError, showToast, toast } from '../ui/feedback';
import { backend, open, signIn } from './helpers';

const api = (status: number, code = '') => new ApiError(status, code, 'pq: duplicate key value violates');
const refusal = (status: number, code: string) => Response.json({ code, message: 'pq: duplicate key' }, { status });

beforeEach(async () => {
  toast.value = null;
  vi.spyOn(console, 'error').mockImplementation(() => undefined);
  await setLocale('ru');
});

/** Коды, которые отдаёт бэкенд (backend/internal/...). */
const known: [number, string, string, 'retry' | 'plans' | undefined][] = [
  [0, 'NETWORK', 'Нет интернета', 'retry'],
  [504, 'QUERY_TIMEOUT', 'Сервер долго не отвечает', 'retry'],
  [400, 'INVALID_INPUT', 'Что-то заполнено неверно', undefined],
  [400, 'INVALID_PHONE', 'Номер телефона введён неверно', undefined],
  [401, 'OTP_EXPIRED', 'Код устарел', undefined],
  [401, 'OTP_INCORRECT', 'Код не подошёл', undefined],
  [401, 'UNAUTHORIZED', 'Нужно войти заново', undefined],
  [403, 'FORBIDDEN', 'Нет доступа', undefined],
  [400, 'FRIEND_SELF', 'Это ваш код', undefined],
  [404, 'NOT_FOUND', 'Этого больше нет', undefined],
  [409, 'CONFLICT', 'Данные уже изменились', 'retry'],
  [402, 'PREMIUM_REQUIRED', 'Это доступно с подпиской Premium', 'plans'],
  [403, 'PLAN_UPGRADE_REQUIRED', 'Это не входит в ваш тариф', 'plans'],
  [403, 'LIST_LIMIT_REACHED', 'Больше списков создать нельзя', 'plans'],
  [429, 'AI_LIMIT_REACHED', 'Лимит AI Pora на сегодня исчерпан', undefined],
  [429, 'AI_BUDGET_EXCEEDED', 'Лимит AI Pora на этот месяц исчерпан', undefined],
  [502, 'AI_UNAVAILABLE', 'AI Pora сейчас не отвечает', 'retry'],
  [429, 'TOO_MANY_REQUESTS', 'Слишком много попыток', 'retry'],
  [429, '', 'Слишком много попыток', 'retry'],
  [413, '', 'Файл слишком большой', undefined],
  [404, '', 'Этого больше нет', undefined],
];

describe('ошибка словами', () => {
  it.each(known)('%i %s — «%s»', (status, code, title, remedy) => {
    const text = failureText(api(status, code));
    expect(text.title).toBe(title);
    expect(text.hint).toBeTruthy();
    expect(text.remedy).toBe(remedy);
  });

  it('неизвестная причина: что не вышло и что делать, без текста сервера', () => {
    expect(failureText(api(500, 'INTERNAL_ERROR')).title).toBe('Pora временно недоступна');
    expect(failureText(api(500, 'INTERNAL_ERROR'), 'changeFailed').title).toBe('Не удалось сохранить');
    const crash = failureText(new TypeError('x is undefined'));
    expect(crash).toMatchObject({ title: 'Что-то пошло не так', remedy: 'retry' });
    for (const error of [api(418, 'TEAPOT'), api(500), new TypeError('x is undefined'), 'boom']) expect(failureLine(failureText(error))).not.toMatch(/pq|TEAPOT|undefined|boom|\{/);
  });

  it('неизвестная поломка попадает в журнал', () => {
    const crash = new TypeError('x');
    failureText(crash);
    expect(console.error).toHaveBeenCalledWith(crash);
  });

  it('на всех языках есть свои слова', async () => {
    const seen = new Map<string, Set<string>>();
    for (const locale of Object.keys(locales) as Locale[]) {
      await setLocale(locale);
      for (const [status, code] of known) {
        const line = failureLine(failureText(api(status, code)));
        expect(line).not.toMatch(/error[A-Z]|\{/);
        const lines = seen.get(`${status}${code}`) ?? new Set();
        seen.set(`${status}${code}`, lines.add(line));
      }
    }
    for (const lines of seen.values()) expect(lines.size).toBe(5);
  });

  it('AI: свой ключ, сбой ответа и меню не до конца', () => {
    expect(aiFailure(api(401, 'AI_KEY')).title).toBe('Сервис AI не принял ваш ключ');
    expect(aiFailure(api(500, 'INTERNAL_ERROR')).title).toBe('AI Pora сейчас не отвечает');
    expect(aiFailure(new TypeError('x')).title).toBe('AI Pora сейчас не отвечает');
    expect(aiFailure(api(429, 'AI_LIMIT_REACHED')).title).toBe('Лимит AI Pora на сегодня исчерпан');
    expect(aiFailure(api(0, 'NETWORK')).title).toBe('Нет интернета');
    expect(aiFailure(api(502, 'MENU_INCOMPLETE')).title).toBe('Не удалось составить меню до конца');
  });

  it('рецепт: у каждой причины своё объяснение', () => {
    const titles = (['invalidUrl', 'http', 'noIngredients', 'youtube'] as const).map((kind) => recipeFailure(kind).title);
    expect(titles).toEqual(['Это не похоже на ссылку', 'Страница с рецептом не открылась', 'Ингредиенты на странице не нашлись', 'Не удалось прочитать рецепт из видео']);
    expect(recipeFailure('ai', api(429, 'AI_LIMIT_REACHED')).title).toBe('Лимит AI Pora на сегодня исчерпан');
    expect(recipeFailure('ai').title).toBe('AI Pora сейчас не отвечает');
    expect(recipeFailure('http', api(0, 'NETWORK')).title).toBe('Нет интернета');
    expect(recipeFailure('http', api(502, 'BAD_GATEWAY')).title).toBe('Страница с рецептом не открылась');
  });

  it('приглашение и чужая ссылка', () => {
    expect(inviteFailure(api(404, 'NOT_FOUND')).title).toBe('Код приглашения не подошёл');
    expect(inviteFailure(api(500)).title).not.toBe('Код приглашения не подошёл');
    // Испорченный адрес страницы — это «такого нет», а не «заполнено неверно».
    expect(loadFailure(api(400, 'INVALID_INPUT')).title).toBe('Этого больше нет');
  });
});

describe('блок ошибки', () => {
  const show = (props: object) => mount(ErrorBlock, { props: props as never, global: { stubs: { RouterLink: { props: ['to'], template: '<a :href="to"><slot /></a>' } } } });

  it('объясняет и даёт повторить', async () => {
    const retry = vi.fn();
    const block = show({ failure: failureText(api(0, 'NETWORK')), retry });
    expect(block.get('[role=alert]').text()).toContain('Нет интернета');
    expect(block.text()).toContain('Проверьте подключение');
    await block.get('button').trigger('click');
    expect(retry).toHaveBeenCalledOnce();
  });

  it('ведёт к тарифам и не предлагает бесполезный повтор', () => {
    expect(show({ failure: failureText(api(402, 'PREMIUM_REQUIRED')), retry: vi.fn() }).get('a').attributes('href')).toBe('/premium');
    const wrong = show({ failure: failureText(api(401, 'OTP_INCORRECT')), retry: vi.fn() });
    expect(wrong.find('button').exists()).toBe(false);
    expect(show({ failure: failureText(api(0, 'NETWORK')) }).find('button').exists()).toBe(false);
    expect(show({ failure: null }).find('[role=alert]').exists()).toBe(false);
  });
});

describe('короткие сообщения', () => {
  const layer = () => mount(FeedbackLayer, { global: { stubs: { transition: false, RouterLink: { props: ['to'], template: '<a :href="to"><slot /></a>' } } } });

  it('отличаются видом, ошибка держится дольше и даёт повторить', async () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] });
    try {
      const page = layer();
      showToast('Готово', 'success');
      await flushPromises();
      expect(page.get('.toast').attributes('data-type')).toBe('success');
      vi.advanceTimersByTime(4000);
      expect(toast.value).toBeNull();

      const retry = vi.fn();
      showError(api(0, 'NETWORK'), 'changeFailed', retry);
      await flushPromises();
      expect(toast.value!.text).toBe('Нет интернета. Проверьте подключение и попробуйте ещё раз');
      vi.advanceTimersByTime(4000);
      expect(toast.value!.type).toBe('error');
      await page.get('.toast[data-type=error] button').trigger('click');
      expect(retry).toHaveBeenCalledOnce();
      expect(toast.value).toBeNull();
      page.unmount();
    } finally {
      vi.useRealTimers();
    }
  });

  it('с тарифом — ссылка на тарифы', async () => {
    const page = layer();
    showError(api(403, 'PLAN_UPGRADE_REQUIRED'));
    await flushPromises();
    expect(page.get('.toast a').attributes('href')).toBe('/premium');
    page.unmount();
  });
});

describe('страницы', () => {
  it('списки не открылись: причина и повтор', async () => {
    signIn();
    let broken = true;
    backend({ 'GET /user/groups': () => (broken ? refusal(500, 'INTERNAL_ERROR') : { families: null, 'personal-lists': null }) });
    const page = await open(GroupsPage, '/');
    expect(page.get('[role=alert]').text()).toContain('Не удалось загрузить списки');
    expect(page.text()).not.toContain('pq:');
    broken = false;
    await page.get('[role=alert] button').trigger('click');
    await flushPromises();
    expect(page.find('[role=alert]').exists()).toBe(false);
    page.unmount();
  });

  it('удалённый товар: объяснение без повтора', async () => {
    signIn();
    backend({ 'GET /items/x': () => refusal(404, 'NOT_FOUND') });
    const page = await open(ItemPage, '/lists/l/items/x', { list: 'l', id: 'x' });
    expect(page.get('[role=alert]').text()).toContain('Этого больше нет');
    expect(page.find('[role=alert] button').exists()).toBe(false);
    page.unmount();
  });

  it('код приглашения не подошёл', async () => {
    signIn();
    backend({});
    const page = await open(JoinPage, '/join', { code: '' });
    await page.find('input').setValue('?');
    await page.find('form').trigger('submit');
    await flushPromises();
    expect(page.get('[role=alert]').text()).toContain('попросите новый');
    page.unmount();
  });

  it('рецепт: неверная ссылка и закрытая страница', async () => {
    signIn();
    backend({ 'GET /subscription': () => ({ premium: true }) });
    const page = await open(RecipePage, '/lists/l/recipe', { id: 'l' });
    await page.find('input').setValue('рецепт борща');
    await page.find('form').trigger('submit');
    // Ссылку проверяет общий с приложением разбор, он загружается отдельно.
    await vi.waitFor(() => expect(page.get('[role=alert]').text()).toContain('Это не похоже на ссылку'), 10_000);
    await page.find('input').setValue('https://example.com/a');
    await page.find('form').trigger('submit');
    await vi.waitFor(() => expect(page.get('[role=alert]').text()).toContain('Страница с рецептом не открылась'), 10_000);
    page.unmount();
  }, 15_000);

  it('меню: исчерпан лимит AI', async () => {
    signIn();
    backend({ 'GET /subscription': () => ({ premium: true, 'week-menu': true }), 'POST /ai/chat/completions': () => refusal(429, 'AI_LIMIT_REACHED') });
    const page = await open(WeekMenuPage, '/pora/menu');
    await vi.waitFor(() => expect(page.find('form').exists()).toBe(true), 10_000);
    await page.find('form').trigger('submit');
    await vi.waitFor(() => expect(page.get('[role=alert]').text()).toContain('Лимит AI Pora на сегодня исчерпан'), 10_000);
    page.unmount();
  }, 15_000);

  it('Premium: тарифы не пришли — объяснение и повтор, страница на месте', async () => {
    signIn();
    let down = true;
    backend({ 'GET /subscription': () => ({ premium: false }), 'GET /subscription/plans': () => (down ? refusal(500, 'INTERNAL_ERROR') : { plans: [] }) });
    const page = await open(PremiumPage, '/premium');
    expect(page.get('[role=alert]').text()).toContain('Не удалось загрузить');
    down = false;
    await page.get('[role=alert] button').trigger('click');
    await flushPromises();
    expect(page.find('[role=alert]').exists()).toBe(false);
    page.unmount();
  });

  it('профиль: файл не открылся как фото', async () => {
    signIn();
    backend({ 'GET /user/me': () => ({ user: { id: 'u', name: 'Аня' } }) });
    vi.stubGlobal('createImageBitmap', vi.fn(async () => { throw new Error('decode'); }));
    const page = await open(ProfilePage, '/settings/profile', { editing: true });
    const file = page.get('input[type=file]');
    Object.defineProperty(file.element, 'files', { value: [new File(['x'], 'x.txt')] });
    await file.trigger('change');
    await flushPromises();
    expect(page.get('[role=alert]').text()).toContain('Не удалось открыть фото');
    page.unmount();
  });

  it('ингредиенты: добавились не все или ни одного', async () => {
    signIn();
    setActivePinia(createPinia());
    let answers: (() => unknown)[] = [() => ({}), () => refusal(500, 'INTERNAL_ERROR')];
    backend({ 'POST /lists/l/item': () => answers.shift()!() });
    const two = [{ name: 'Молоко' }, { name: 'Хлеб' }] as Parameters<typeof addIngredients>[1];
    const partly = await addIngredients('l', two);
    expect(partly.added).toBe(1);
    expect(partly.failure?.title).toBe('Часть продуктов не добавилась');
    answers = [() => refusal(404, 'NOT_FOUND'), () => refusal(404, 'NOT_FOUND')];
    expect(await addIngredients('l', two)).toMatchObject({ added: 0, failure: { title: 'Этого больше нет' } });
  });
});
