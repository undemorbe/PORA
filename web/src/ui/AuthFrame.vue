<script setup lang="ts">
/** Экран входа: слева форма, справа картина. */
import bouquet from '../assets/art/bouquet.webp';
import party from '../assets/art/party.webp';
import star from '../assets/art/star.webp';
import { isWinter } from '../domain/season';
import PaintedCanvas from '../landing/PaintedCanvas.vue';
import LightGarland from './LightGarland.vue';
import SnowFall from './SnowFall.vue';

const winter = isWinter();
</script>

<template>
  <div class="split">
    <div class="login stack">
      <RouterLink class="brand" to="/about"><img src="/icon.png" width="48" height="48" alt="" />Pora</RouterLink>
      <slot />
    </div>
    <div class="picture" aria-hidden="true">
      <PaintedCanvas scene="night" :winter="winter" />
      <template v-if="winter"><LightGarland /><SnowFall class="over" /></template>
      <img class="star a" :src="star" data-halo="1.35" width="420" height="420" alt="" />
      <img class="star b" :src="star" data-halo="1.35" width="420" height="420" alt="" />
      <img class="bouquet" :src="winter ? party : bouquet" width="1200" height="1200" alt="" />
    </div>
  </div>
</template>

<style scoped>
/* Прижато к верху, а не по центру: иначе каждая новая строка сдвигает всю форму. */
.login { width: min(100%, 440px); min-height: 100dvh; margin: 0 auto; padding: clamp(32px, 14dvh, 140px) 20px 32px; gap: 40px; }
.brand { display: flex; align-items: center; gap: 12px; font-size: 1.5rem; font-weight: 700; }
.picture { display: none; }
@media (min-width: 900px) {
  .split { display: grid; grid-template-columns: 1fr 1fr; }
  .picture { position: relative; display: block; overflow: hidden; }
  .picture > img { position: absolute; height: auto; }
  .over { position: absolute; }
  .bouquet { bottom: 4%; left: 50%; width: min(44vw, 74dvh); margin-left: calc(min(44vw, 74dvh) / -2); transform-origin: 50% 92%; animation: pop-in 0.9s var(--ease-spring) backwards; }
  .star { animation: bob 6s ease-in-out infinite; }
  .a { top: 10%; left: 16%; width: 64px; }
  .b { top: 18%; right: 14%; width: 44px; animation-delay: -3s; }
}
</style>
