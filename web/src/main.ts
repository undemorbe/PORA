import { createPinia } from 'pinia';
import { createApp } from 'vue';
import App from './App.vue';
import { initLocale } from './i18n';
import { router } from './router';
import './styles.css';

await initLocale();
createApp(App).use(createPinia()).use(router).mount('#app');
