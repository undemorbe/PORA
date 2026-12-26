<script setup lang="ts">
/** Новогоднее убранство приложения: гирлянда над страницей, ёлка в боковом меню, снег позади содержимого. */
import fir from '../assets/art/fir.webp';
import LightGarland from './LightGarland.vue';
import SnowFall from './SnowFall.vue';
</script>

<template>
  <div class="winter" aria-hidden="true">
    <SnowFall class="snow" sparse />
    <div class="lights"><LightGarland /></div>
    <img class="fir" :src="fir" width="960" height="960" alt="" loading="lazy" decoding="async" />
  </div>
</template>

<style scoped>
/* Вне потока: иначе убранство заняло бы ячейку сетки каркаса. */
.winter { position: absolute; inset: 0; pointer-events: none; }
/* Снег — под текстом и плитками: на списках он не мешает читать. */
.winter > .snow { z-index: -1; }
:root[data-theme='light'] .winter > .snow { filter: brightness(0.86) saturate(2.4); }
.lights { position: absolute; inset: 0 0 auto; height: 96px; overflow: hidden; pointer-events: none; }
:root[data-theme='dark'] .lights { --wire: #3f7a63; }
.fir { display: none; }
@media (min-width: 900px) {
  .lights { left: 220px; }
}
/* На низком экране ёлка закрыла бы пункты меню. */
@media (min-width: 900px) and (min-height: 560px) {
  .fir { position: fixed; z-index: 21; bottom: 12px; left: 8px; display: block; width: 204px; height: auto; pointer-events: none; }
}
</style>
