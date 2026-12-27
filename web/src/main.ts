import { createPinia } from 'pinia';
import { createApp } from 'vue';
import App from './App.vue';
import { captureAttribution } from './domain/attribution';
import { initLocale } from './i18n';
import { router } from './router';
import './styles.css';

// Возврат из Google, Apple или бота — не источник перехода.
captureAttribution(location.href, location.pathname === '/login/return' ? '' : document.referrer);
await initLocale();
createApp(App).use(createPinia()).use(router).mount('#app');
