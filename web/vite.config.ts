import { readFileSync } from 'node:fs';
import vue from '@vitejs/plugin-vue';
import { defineConfig } from 'vitest/config';

const backend = process.env.PORA_BACKEND ?? 'http://localhost:5040';

const { version } = JSON.parse(readFileSync(new URL('./package.json', import.meta.url), 'utf8'));

export default defineConfig({
  plugins: [vue()],
  define: { __APP_VERSION__: JSON.stringify(version) },
  build: {
    // CSP запрещает data: для шрифтов и скриптов — всё отдельными файлами.
    assetsInlineLimit: 0,
    chunkSizeWarningLimit: 700,
  },
  server: {
    port: 5174,
    // Dev: тот же origin, что и в проде через nginx — без CORS.
    proxy: {
      '/api': { target: backend, ws: true },
      '/uploads': backend,
    },
  },
  test: {
    environment: 'jsdom',
    globals: true,
    setupFiles: './src/test/setup.ts',
  },
});
