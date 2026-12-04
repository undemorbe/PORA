import { expect, it } from 'vitest';
import { nextTick, ref } from 'vue';
import { useQuery } from './query';

it('опоздавший ответ не затирает новый', async () => {
  const key = ref('old');
  const resolve: Record<string, (value: string) => void> = {};
  const query = useQuery(() => {
    const name = key.value;
    return new Promise<string>((done) => (resolve[name] = done));
  });

  key.value = 'new';
  await nextTick();
  resolve.new('new');
  resolve.old('old');
  await new Promise((done) => setTimeout(done));

  expect(query.data).toBe('new');
  expect(query.loading).toBe(false);
});
