import vue from '@vitejs/plugin-vue';
import { defineConfig } from 'vitest/config';

export default defineConfig({
  plugins: [vue()],
  // Относительные пути: сборка не знает случайный адрес, по которому её откроют.
  base: './',
  server: {
    port: 5173,
    // Dev: тот же origin, что и в проде через nginx. ADMIN_PATH — как в backend/.env.
    proxy: {
      '/api': {
        target: 'http://localhost:5040',
        headers: process.env.ADMIN_PATH ? { 'X-Admin-Path': process.env.ADMIN_PATH } : {},
      },
    },
  },
  test: {
    environment: 'jsdom',
    globals: true,
    unstubGlobals: true,
  },
});
