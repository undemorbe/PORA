/// <reference types="vite/client" />
interface ImportMetaEnv {
  readonly VITE_YANDEX_METRIKA_ID?: string;
  readonly VITE_YANDEX_METRIKA_WEBVISOR?: string;
}
interface ImportMeta {
  readonly env: ImportMetaEnv;
}
declare const __APP_VERSION__: string;
declare module '*/generated/core.js';
declare module '*/generated/assistant.js';
