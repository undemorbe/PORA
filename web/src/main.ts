import { createPinia } from 'pinia';
import { createApp } from 'vue';
import App from './App.vue';
import { captureAttribution } from './domain/attribution';
import { initLocale } from './i18n';
import { router } from './router';
import './styles.css';

captureAttribution(location.href, document.referrer);
await initLocale();
createApp(App).use(createPinia()).use(router).mount('#app');
