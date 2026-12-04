import { onSocketMessage, startSocket, stopSocket } from '../api/socket';
import { signIn } from './helpers';

class FakeSocket {
  static all: FakeSocket[] = [];
  onopen?: () => void;
  onclose?: () => void;
  onmessage?: (e: { data: string }) => void;
  constructor(readonly url: string, readonly protocols: string[]) {
    FakeSocket.all.push(this);
  }
  close() {
    this.onclose?.();
  }
}

it('соединяется без токена в адресе, переподключается и останавливается', async () => {
  vi.useFakeTimers();
  vi.stubGlobal('WebSocket', FakeSocket);
  signIn();
  const got: unknown[] = [];
  const off = onSocketMessage((m) => got.push(m));
  startSocket();
  await vi.advanceTimersByTimeAsync(0);
  const [first] = FakeSocket.all;
  expect(first!.url).not.toContain('a=');
  expect(first!.url.endsWith('/api/websocket')).toBe(true);
  expect(first!.protocols).toEqual(['pora', 'a']);
  first!.onmessage!({ data: 'мусор' });
  first!.onmessage!({ data: '{"list-id":"l"}' });
  expect(got).toEqual([{ 'list-id': 'l' }]);

  first!.onclose!();
  await vi.advanceTimersByTimeAsync(3_000);
  expect(FakeSocket.all).toHaveLength(2);
  stopSocket();
  await vi.advanceTimersByTimeAsync(120_000);
  expect(FakeSocket.all).toHaveLength(2);
  off();
  vi.useRealTimers();
});
