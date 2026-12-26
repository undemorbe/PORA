<script setup lang="ts">
/** Главная для гостей: каждая секция — картина Ван Гога, в которую пришли за продуктами. */
import { computed, ref } from 'vue';
import almond from '../assets/art/almond.webp';
import bouquet from '../assets/art/bouquet.webp';
import cafe from '../assets/art/cafe.webp';
import chair from '../assets/art/chair.webp';
import cypress from '../assets/art/cypress.webp';
import fir from '../assets/art/fir.webp';
import moon from '../assets/art/moon.webp';
import painter from '../assets/art/painter.webp';
import party from '../assets/art/party.webp';
import star from '../assets/art/star.webp';
import village from '../assets/art/village.webp';
import { useContent } from '../content';
import { isWinter } from '../domain/season';
import DemoList from '../landing/DemoList.vue';
import PaintedCanvas from '../landing/PaintedCanvas.vue';
import { vReveal } from '../landing/reveal';
import { vTilt } from '../landing/tilt';
import ScenePlaque from '../landing/ScenePlaque.vue';
import ShopCard from '../landing/ShopCard.vue';
import { useSession } from '../stores/session';
import LightGarland from '../ui/LightGarland.vue';
import ProductArt from '../ui/ProductArt.vue';
import SiteFooter from '../ui/SiteFooter.vue';
import SiteHeader from '../ui/SiteHeader.vue';
import SnowFall from '../ui/SnowFall.vue';
import { useTitle } from '../ui/title';

const STARS = 5;
/** Картинки к `recipe.ingredients` по порядку. */
const INGREDIENTS = ['onion', 'cheese', 'bread', 'butter'];
const winter = isWinter();
const content = useContent();
const session = useSession();
const text = computed(() => content.value?.landing);
const start = computed(() => (session.signedIn ? { to: '/', label: text.value!.open } : { to: '/login', label: text.value!.hero.try }));
useTitle(() => text.value?.hero.title);

/** Слои первого экрана чуть сдвигаются за указателем: −1…1 от центра. */
const tilt = ref({ x: 0, y: 0 });
function lean(e: PointerEvent): void {
  if (e.pointerType !== 'mouse') return;
  const box = (e.currentTarget as HTMLElement).getBoundingClientRect();
  tilt.value = { x: ((e.clientX - box.left) / box.width) * 2 - 1, y: ((e.clientY - box.top) / box.height) * 2 - 1 };
}
</script>

<template>
  <div v-if="text" class="landing">
    <SnowFall v-if="winter" />
    <section class="scene hero" :style="{ '--x': tilt.x, '--y': tilt.y }" @pointermove="lean" @pointerleave="tilt = { x: 0, y: 0 }">
      <PaintedCanvas scene="night" :winter="winter" />
      <LightGarland v-if="winter" />
      <SiteHeader over :class="{ lit: winter }" />
      <div class="sky" aria-hidden="true">
        <span class="layer moon"><img :src="moon" data-halo="1.02" width="960" height="960" alt="" /></span>
        <span v-for="n in STARS" :key="n" class="layer star" :class="`s${n}`"><img :src="star" data-halo="1.35" width="420" height="420" alt="" /></span>
      </div>
      <span class="layer village" aria-hidden="true"><img :src="village" width="1200" height="561" alt="" /></span>
      <span class="layer cypress" :class="{ fir: winter }" aria-hidden="true"><img :src="winter ? fir : cypress" width="960" height="960" alt="" /></span>
      <span class="layer bouquet" aria-hidden="true"><img :src="winter ? party : bouquet" width="1200" height="1200" alt="" fetchpriority="high" /></span>
      <div class="copy" data-calm>
        <h1>{{ text.hero.title }}</h1>
        <p>{{ text.hero.text }}</p>
        <RouterLink class="btn sun" :to="start.to">{{ start.label }}</RouterLink>
      </div>
      <ScenePlaque class="corner" :text="text.hero.plaque" />
    </section>

    <section class="scene demo">
      <PaintedCanvas scene="wheat" />
      <div class="split">
        <div v-reveal class="copy" data-calm>
          <h2>{{ text.demo.title }}</h2>
          <p>{{ text.demo.text }}</p>
          <ScenePlaque :text="text.demo.plaque" />
        </div>
        <DemoList v-reveal v-tilt="3" :text="text.demo" />
      </div>
    </section>

    <section class="scene shop">
      <div class="split">
        <img v-reveal v-tilt class="art chair" :src="chair" width="960" height="960" alt="" decoding="async" />
        <div class="copy">
          <h2 v-reveal>{{ text.shop.title }}</h2>
          <p v-reveal>{{ text.shop.text }}</p>
          <ScenePlaque v-reveal :text="text.shop.plaque" />
        </div>
        <ShopCard v-reveal v-tilt="7" :text="text.shop" :items="text.demo.items" />
      </div>
    </section>

    <section class="scene recipe">
      <PaintedCanvas scene="cafe" />
      <div class="split">
        <div v-reveal class="copy" data-calm>
          <h2>{{ text.recipe.title }}</h2>
          <p>{{ text.recipe.text }}</p>
          <ScenePlaque :text="text.recipe.plaque" />
        </div>
        <figure>
          <figcaption v-reveal>{{ text.recipe.dish }}</figcaption>
          <ul>
            <li v-for="(name, i) in text.recipe.ingredients" :key="i" v-reveal :style="{ '--i': i + 1 }"><ProductArt :art="INGREDIENTS[i]" />{{ name }}</li>
          </ul>
          <img v-reveal v-tilt class="art" :src="cafe" width="960" height="960" alt="" decoding="async" />
        </figure>
      </div>
    </section>

    <section class="scene helper">
      <PaintedCanvas scene="portrait" />
      <div class="split">
        <img v-reveal v-tilt class="art painter" :src="painter" width="960" height="960" alt="" decoding="async" />
        <div class="talk">
          <div v-reveal class="copy" data-calm>
            <h2>{{ text.helper.title }}</h2>
            <p>{{ text.helper.text }}</p>
            <ScenePlaque :text="text.helper.plaque" />
          </div>
          <p v-reveal class="say ask">{{ text.helper.question }}</p>
          <p v-reveal class="say" :style="{ '--i': 3 }">{{ text.helper.answer }}</p>
        </div>
      </div>
    </section>

    <section class="scene family">
      <PaintedCanvas scene="almond" />
      <img class="branch left" :src="almond" width="960" height="960" alt="" decoding="async" />
      <img class="branch right" :src="almond" width="960" height="960" alt="" decoding="async" />
      <div v-reveal class="copy" data-calm>
        <h2>{{ text.family.title }}</h2>
        <p>{{ text.family.text }}</p>
        <RouterLink class="btn dark" :to="start.to">{{ start.label }}</RouterLink>
        <p class="free">{{ text.free }}</p>
        <ScenePlaque :text="text.family.plaque" />
      </div>
    </section>
  </div>
  <div v-else class="wait" />
  <SiteFooter />
</template>

<style scoped>
.landing ::selection { background: #ffd03b; color: #191919; }
.wait { min-height: 100svh; background: #1a3591; }
.landing { overflow: hidden; color: #191919; }
.scene { position: relative; isolation: isolate; overflow: hidden; }
.split { position: relative; display: grid; gap: 40px; max-width: 1240px; margin: 0 auto; padding: 88px 20px; }
.copy { position: relative; display: grid; gap: 20px; align-content: center; }
h1, h2 { font-weight: 700; letter-spacing: -0.02em; line-height: 1.04; text-wrap: balance; overflow-wrap: break-word; }
h1 { font-size: clamp(2.5rem, 6.4vw, 5rem); }
h2 { font-size: clamp(2.125rem, 4.6vw, 3.75rem); }
.copy p:not(.plaque) { max-width: 40ch; font-size: clamp(1.125rem, 1.5vw, 1.3125rem); line-height: 1.45; }
.landing .btn { justify-self: start; }
.sun { min-height: 60px; padding: 12px 32px; border-radius: 20px; background: #ffd03b; color: #191919; font-size: 1.1875rem; font-weight: 700; }
.dark { min-height: 60px; padding: 12px 32px; border-radius: 20px; background: #14286b; color: #fff; font-size: 1.1875rem; font-weight: 700; }
@media (hover: hover) {
  .sun:hover { background: #ffe07a !important; }
  .dark:hover { background: #1d3fbb !important; }
}

/* Звёздная ночь */
.hero { min-height: max(100svh, 780px); color: #fff; }
.hero :focus-visible, .recipe :focus-visible, .shop :focus-visible { outline-color: #fff; }
.hero .copy { z-index: 2; margin: 0 20px; padding-top: 104px; animation: rise 0.9s var(--ease-out) backwards; }
.layer { position: absolute; display: block; transform: translate3d(calc(var(--x) * var(--far, 6) * -1px), calc(var(--y) * var(--far, 6) * -1px), 0); transition: transform 0.9s var(--ease-out); }
.layer img { width: 100%; height: auto; }
/* Шапка — под гирляндой. */
.hero .lit { top: 34px; }
.hero .lit ~ .copy { padding-top: 132px; }
.moon { top: 9%; right: -8%; width: 34vw; max-width: 200px; --far: 10; }
.moon img { animation: sway 9s ease-in-out infinite alternate; }
.star { width: 32px; --far: 16; }
.star img { animation: twinkle 5s ease-in-out infinite alternate; }
.s1 { top: 9%; left: 46%; }
.s2 { top: 52%; left: 5%; width: 38px; }
.s3 { top: 60%; right: 6%; width: 34px; }
.s4 { top: 47%; right: 30%; width: 24px; }
.s5 { display: none; }
.s2 img { animation-delay: -1.6s; }
.s3 img { animation-delay: -3s; }
.s4 img { animation-delay: -4.1s; }
.village { bottom: 2%; left: -12%; width: 90%; max-width: 620px; --far: 14; }
.cypress { bottom: -3%; right: -26%; width: 74%; max-width: 620px; --far: 26; }
.cypress img { transform-origin: 50% 100%; animation: wind 7s ease-in-out infinite alternate; }
.bouquet { z-index: 1; bottom: -1%; left: 50%; width: min(94vw, 48svh); margin-left: calc(min(94vw, 48svh) / -2); --far: 40; }
.bouquet img { transform-origin: 50% 92%; animation: arrive 1.1s var(--ease-spring) backwards, breathe 5s ease-in-out 1.1s infinite alternate; }
.corner { display: none; }

/* Пшеничное поле */
.demo .split { padding-block: 96px 120px; }

/* Жёлтый стул */
.shop { background: #a8d8cc; }
.art { width: 100%; height: auto; }
.chair { max-width: 440px; margin: 0 auto; }
.card3 { justify-self: center; }

/* Терраса кафе */
.recipe { color: #fff; }
figure { position: relative; display: grid; justify-items: center; width: 100%; max-width: 560px; margin: 0 auto; }
figcaption { z-index: 1; padding: 10px 18px; border-radius: 14px; background: #fff; color: #191919; font-size: 1.125rem; font-weight: 700; }
figure ul { z-index: 1; display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; width: 100%; margin-top: 14px; }
figure li { display: grid; justify-items: center; gap: 4px; padding: 12px 4px; border-radius: 18px; background: #fff; color: #191919; font-weight: 500; text-align: center; }
figure li img { width: 72%; transition: transform 0.45s var(--ease-spring); }
@media (hover: hover) { figure li:hover img { transform: translateY(-8px) scale(1.16) rotate(-6deg); } }
figure .art { margin-top: -6%; }

/* Автопортрет */
.painter { max-width: 520px; margin: 0 auto; }
.talk { display: grid; gap: 14px; align-content: center; }
.say { width: fit-content; max-width: min(88%, 420px); padding: 14px 20px; border-radius: 22px 22px 22px 6px; background: #fff; color: #191919; font-size: 1.125rem; }
.ask { justify-self: end; margin-top: 12px; border-radius: 22px 22px 6px; background: #191919; color: #fff; }

/* Цветущий миндаль */
.family { padding: 200px 20px 220px; }
.family .copy { max-width: 760px; margin: 0 auto; justify-items: center; text-align: center; }
.family .btn, .family .plaque { justify-self: center; }
.family .free { font-size: 1.0625rem !important; }
.branch { position: absolute; width: min(74vw, 620px); height: auto; animation: wind 8s ease-in-out infinite alternate; }
.left { bottom: -40px; left: -60px; transform-origin: 0 80%; }
.right { top: -70px; right: -60px; scale: -1 1; transform-origin: 50% 80%; animation-delay: -4s; }

@keyframes sway { from { transform: rotate(-5deg); } to { transform: rotate(4deg); } }
@keyframes twinkle { from { transform: rotate(-12deg) scale(0.86); } to { transform: rotate(10deg) scale(1.12); } }
@keyframes wind { from { transform: skewX(-1.4deg) rotate(-0.6deg); } to { transform: skewX(1.6deg) rotate(0.8deg); } }
@keyframes arrive { from { opacity: 0; transform: translateY(90px) scale(0.86); } }
@keyframes breathe { to { transform: scale(1.012, 0.99) rotate(0.6deg); } }

@media (min-width: 900px) {
  .split { grid-template-columns: 1fr 1fr; align-items: center; gap: 72px; min-height: 780px; padding: 112px 40px; }
  .hero { display: grid; min-height: max(100svh, 700px); }
  .hero .copy { width: min(50vw, 660px); margin: 0 0 0 max(40px, calc((100vw - 1160px) / 2)); padding: 40px 0 150px; }
  .hero h1 { font-size: clamp(3rem, 5.4vw, 5.25rem); }
  .hero .lit { top: 48px; }
  .hero .lit ~ .copy { padding-top: 40px; }
  .moon { top: 9%; right: 27%; width: 17vw; max-width: 270px; }
  .star { width: 44px; }
  .s1 { top: 14%; left: 34%; }
  .s2 { top: 74%; left: 46%; width: 40px; }
  .s3 { top: 12%; right: 8%; width: 58px; }
  .s4 { top: 46%; right: 45%; width: 34px; }
  .s5 { display: block; top: 42%; right: 4%; width: 40px; }
  .village { bottom: 3%; left: calc(max(40px, (100vw - 1160px) / 2) + 170px); width: 34vw; max-width: 620px; }
  .cypress { right: -9%; bottom: -5%; width: min(50vw, 88svh); max-width: none; }
  .bouquet { left: auto; right: 9%; bottom: -3%; width: min(46vw, 78svh); margin: 0; }
  .corner { display: grid; position: absolute; z-index: 2; left: max(40px, calc((100vw - 1160px) / 2)); bottom: 32px; }
  .demo .split { grid-template-columns: 1fr 520px; }
  .shop .split { grid-template-columns: 1.1fr 1fr 340px; gap: 48px; }
  .chair { width: 124%; max-width: none; margin-left: -14%; }
  .family { padding: 220px 40px 240px; }
  .branch { width: min(34vw, 680px); }
}
@media (min-width: 900px) and (max-width: 1180px) {
  .shop .split { grid-template-columns: 1fr 340px; }
  .shop .copy { grid-column: 1 / -1; grid-row: 1; }
}
/* Прокрутка разводит слои: дальние отстают. */
@supports (animation-timeline: view()) {
  @media (prefers-reduced-motion: no-preference) {
    .sky, .village, .cypress { animation: drift linear both; animation-timeline: scroll(); animation-range: 0 100svh; }
    .sky { position: absolute; inset: 0; --drop: 160px; }
    .village { --drop: 90px; }
    .cypress { --drop: 50px; }
  }
}
@keyframes drift { to { translate: 0 var(--drop); } }
</style>
