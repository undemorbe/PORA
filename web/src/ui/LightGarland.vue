<script setup lang="ts">
/** Гирлянда: провод провисает волнами, лампочки мигают и покачиваются. */
import blue from '../assets/art/bulb-blue.webp';
import gold from '../assets/art/bulb-gold.webp';
import mint from '../assets/art/bulb-mint.webp';
import red from '../assets/art/bulb-red.webp';

const BULBS = [gold, red, mint, blue];
const SWAGS = 4;
const PER_SWAG = 5;
/** Провис провода в долях высоты: 0 у крепления, 1 посередине. */
const sag = (u: number) => 4 * u * (1 - u);
const bulbs = Array.from({ length: SWAGS * PER_SWAG }, (_, i) => {
  const u = ((i % PER_SWAG) + 0.5) / PER_SWAG;
  return { src: BULBS[i % BULBS.length]!, left: ((Math.floor(i / PER_SWAG) + u) / SWAGS) * 100, top: sag(u) * 100, turn: (u - 0.5) * -36, delay: -((i * 7) % 11) * 0.43 };
});
// Квадратичная кривая с контрольной точкой на 200 проходит ровно через 100 посередине.
const wire = Array.from({ length: SWAGS }, (_, i) => `M${i * 100} 0Q${i * 100 + 50} 200 ${i * 100 + 100} 0`).join('');
</script>

<template>
  <div class="garland" aria-hidden="true">
    <svg :viewBox="`0 0 ${SWAGS * 100} 100`" preserveAspectRatio="none"><path :d="wire" vector-effect="non-scaling-stroke" /></svg>
    <span v-for="(bulb, i) in bulbs" :key="i" :style="{ left: `${bulb.left}%`, top: `${bulb.top}%`, rotate: `${bulb.turn}deg` }">
      <img :src="bulb.src" width="160" height="160" alt="" :style="{ animationDelay: `${bulb.delay}s` }" />
    </span>
  </div>
</template>

<style scoped>
.garland { position: absolute; z-index: 1; inset: 0 -2% auto; height: 18px; pointer-events: none; }
svg { position: absolute; inset: 0; width: 100%; height: 100%; overflow: visible; }
path { fill: none; stroke: var(--wire, #123c33); stroke-width: 3; }
span { position: absolute; width: 24px; margin: -3px 0 0 -12px; transform-origin: 50% 0; }
/* Со страницы вокруг стили картинок не наследуем. */
.garland img { position: static; display: block; width: 100%; height: auto; transform-origin: 50% 8%; animation: glow 3.4s ease-in-out infinite alternate; }
@keyframes glow {
  from { filter: brightness(0.62); transform: rotate(-7deg); }
  55% { filter: brightness(1); }
  to { filter: brightness(1.22); transform: rotate(7deg); }
}
/* На телефоне хватает двух волн: остальное уходит за край. */
@media (max-width: 699px) { .garland { right: -104%; } }
@media (min-width: 900px) {
  .garland { height: 34px; }
  span { width: 36px; margin: -4px 0 0 -18px; }
}
</style>
