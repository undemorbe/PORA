import { api, ApiError, clearTokens, freshAccessToken, hasSession, refreshSession, setSessionLostHandler, setTokens } from '../api/client';
import { destinationBody, localImage } from '../api/pora';

const tokens = (n: number) => ({ 'access-token': `a${n}`, 'refresh-token': `r${n}` });
const auth = (init?: RequestInit) => (init?.headers as Record<string, string>).Authorization;

function server(handler: (url: string, init: RequestInit) => Response | Promise<Response>) {
  const mock = vi.fn(async (url: string, init: RequestInit) => handler(url, init));
  vi.stubGlobal('fetch', mock);
  return mock;
}

afterEach(() => {
  clearTokens();
  setSessionLostHandler(null);
});

describe('клиент API', () => {
  it('одним обновлением чинит параллельные 401', async () => {
    setTokens(tokens(1));
    const mock = server((url, init) =>
      url.endsWith('/refresh') ? Response.json(tokens(2)) : auth(init) === 'Bearer a2' ? Response.json({ ok: 1 }) : new Response(null, { status: 401 }));
    await Promise.all([api('/x'), api('/y'), api('/z')]);
    expect(mock.mock.calls.filter(([url]) => url.endsWith('/refresh'))).toHaveLength(1);
    expect(localStorage.getItem('pora-refresh')).toBe('r2');
  });

  it('отказ сервера закрывает сессию, сбой связи — нет', async () => {
    const lost = vi.fn();
    setSessionLostHandler(lost);
    setTokens(tokens(1));
    server((url) => new Response(null, { status: url.endsWith('/refresh') ? 503 : 401 }));
    await expect(api('/x')).rejects.toMatchObject({ status: 0 });
    expect(hasSession()).toBe(true);
    expect(lost).not.toHaveBeenCalled();

    server(() => new Response(null, { status: 401 }));
    await expect(api('/x')).rejects.toMatchObject({ status: 401 });
    expect(hasSession()).toBe(false);
    expect(lost).toHaveBeenCalledOnce();
  });

  it('не возвращает токен, если вышли во время обновления', async () => {
    setTokens(tokens(1));
    server(() => {
      clearTokens();
      return Response.json(tokens(2));
    });
    expect(await refreshSession()).toBe('refused');
    expect(hasSession()).toBe(false);
    expect(await freshAccessToken()).toBeNull();
  });

  it('публичный вызов идёт без токена, ошибка несёт код сервера', async () => {
    setTokens(tokens(1));
    const mock = server(() => Response.json({ code: 'LIST_LIMIT_REACHED' }, { status: 403 }));
    await expect(api('/x', { auth: false })).rejects.toMatchObject({ code: 'LIST_LIMIT_REACHED' });
    expect(auth(mock.mock.calls[0]![1])).toBeUndefined();
    await expect(api('/x')).rejects.toBeInstanceOf(ApiError);
  });

  it('картинки берёт только с адреса сайта', () => {
    expect(localImage('http://api.test/uploads/a.jpg')).toBe('/uploads/a.jpg');
    expect(localImage('https://evil.test/a.jpg')).toBeUndefined();
    expect(destinationBody('a@b.ru')).toEqual({ email: 'a@b.ru' });
    expect(destinationBody('+79001234567')).toEqual({ phone: '+79001234567' });
  });
});
