<script setup lang="ts">
import { PhFlag, PhMinus, PhPlus } from '@phosphor-icons/vue';
import { computed, ref, shallowRef, watch } from 'vue';
import { useRouter } from 'vue-router';
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import { addIngredients } from '../domain/addItems';
import { generateWeekMenu, MENU_SIZE, menuPurchases, parseMenu, type Meal, type MenuPurchase } from '../domain/assistant';
import { ACCOUNT_PREFIX, readJson, writeJson } from '../domain/storage';
import { formatDate, locale, quantityText, t, type MessageKey } from '../i18n';
import { useGroups } from '../stores/groups';
import { useSession } from '../stores/session';
import { useStatistics } from '../stores/statistics';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { aiFailure, loadFailure, type Failure } from '../ui/failure';
import { showError, showFailure, showToast } from '../ui/feedback';
import ListPickerSheet from '../ui/ListPickerSheet.vue';
import PageHeader from '../ui/PageHeader.vue';

/** Меню нужно всю неделю, поэтому хранится в браузере до выхода. */
const KEY = `${ACCOUNT_PREFIX}week-menu`;
const MAX_SERVINGS = 12;
const TYPES: Record<Meal['type'], MessageKey> = { breakfast: 'mealBreakfast', lunch: 'mealLunch', dinner: 'mealDinner' };

const router = useRouter();
const session = useSession();
const statistics = useStatistics();
const groups = useGroups();
const ready = ref(false);
const blocked = ref<Failure | null>(null);
const cuisine = ref('');
const wishes = ref('');
const servings = ref(2);
const meals = shallowRef<Meal[]>([]);
const purchases = shallowRef<MenuPurchase[]>([]);
/** Строки покупок, которые человек отметил или снял сам. */
const toggled = ref<string[]>([]);
const busy = ref(false);
const error = ref<Failure | null>(null);
const picking = ref(false);
const reported = ref(false);

const lines = computed(() => meals.value.map((m) => m.line));
const unfinished = computed(() => !!error.value && meals.value.length > 0 && meals.value.length < MENU_SIZE);
const days = computed(() => [1, 2, 3, 4, 5, 6, 7].map((day) => ({ day, meals: meals.value.filter((m) => m.day === day) })).filter((d) => d.meals.length));
/** По умолчанию выбрано то, чего ещё нет. */
const isSelected = (p: MenuPurchase) => p.available === toggled.value.includes(p.key);
const selected = computed(() => purchases.value.filter(isSelected));
const sections = computed(() =>
  ([['weekMenuToBuy', false], ['weekMenuHave', true]] as const)
    .map(([title, available]) => ({ title, items: purchases.value.filter((p) => p.available === available) }))
    .filter((s) => s.items.length),
);

async function open(): Promise<void> {
  blocked.value = null;
  try {
    if (!(await session.hasPremium('week-menu'))) {
      await router.replace({ name: 'PremiumRoute', query: { from: 'week_menu' } });
      return;
    }
    const saved = readJson<{ servings?: number; meals?: string[] }>(KEY, {});
    servings.value = Math.min(MAX_SERVINGS, Math.max(1, saved.servings ?? servings.value));
    meals.value = await parseMenu(saved.meals ?? []);
    ready.value = true;
    void refreshProducts();
  } catch (e) {
    blocked.value = loadFailure(e);
  }
}
void open();

async function refreshProducts(): Promise<void> {
  await statistics.load();
  toggled.value = [];
}

let count = 0;
watch([lines, servings, () => statistics.products], async () => {
  const current = ++count;
  if (meals.value.length) writeJson(KEY, { servings: servings.value, meals: lines.value });
  const result = await menuPurchases(lines.value, servings.value, statistics.products);
  if (current === count) purchases.value = result;
});

async function generate(): Promise<void> {
  if (busy.value) return;
  const kept = unfinished.value ? lines.value : [];
  busy.value = true;
  error.value = null;
  try {
    await refreshProducts();
    await generateWeekMenu(
      { language: locale.value, cuisine: cuisine.value.trim(), wishes: wishes.value.trim(), products: statistics.products, brief: statistics.brief, meals: kept },
      (done) => {
        if (!done.length) return;
        meals.value = done;
        reported.value = false;
      },
    );
  } catch (e) {
    error.value = aiFailure(e);
  } finally {
    busy.value = false;
  }
}

function weekday(day: number): string {
  // 1 января 2024 — понедельник.
  const name = formatDate(new Date(2024, 0, day), { weekday: 'long' });
  return name[0]!.toUpperCase() + name.slice(1);
}

/** Продукты блюда на все порции: «рис 160 г, молоко 400 мл». */
const ingredients = (meal: Meal): string =>
  meal.ingredients
    .map(({ name, amount, unit }) => {
      const total = amount * servings.value;
      return `${name} ${quantityText(total >= 10 ? Math.round(total) : Number(total.toFixed(2)), unit)}`;
    })
    .join(', ');

function toggle(p: MenuPurchase): void {
  toggled.value = toggled.value.includes(p.key) ? toggled.value.filter((k) => k !== p.key) : [...toggled.value, p.key];
}

async function report(): Promise<void> {
  reported.value = true;
  try {
    await pora.support('AI content report', `Question:\nWeek menu. ${cuisine.value.trim()}. ${wishes.value.trim()}\n\nAnswer:\n${lines.value.join('\n')}`);
    showToast(t('chatReportSent'), 'success');
  } catch (e) {
    reported.value = false;
    showError(e, 'chatReportFailed', report);
  }
}

async function add(list: string): Promise<void> {
  picking.value = false;
  const { failure } = await addIngredients(
    list,
    selected.value.map(({ name, quantity, unit }) => ({ name, quantity: String(quantity), unit, note: '', shopping: { quantity, unit } })),
  );
  if (failure) showFailure(failure);
  else showToast(t('predictionsAdded'), 'success');
  await refreshProducts();
}

async function createFor(shared: boolean): Promise<void> {
  try {
    await add(await groups.create(t('weekMenuTitle'), shared));
  } catch (e) {
    picking.value = false;
    if (e instanceof ApiError && e.code === 'LIST_LIMIT_REACHED') await router.push({ name: 'PremiumRoute', query: { from: 'list_limit' } });
    else showError(e);
  }
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/pora" :title="t('weekMenuTitle')" />
    <ErrorBlock v-if="blocked" page :failure="blocked" :retry="open" />
    <div v-else-if="!ready" class="spinner" role="status" />
    <template v-else>
      <form class="stack folds" @submit.prevent="generate">
        <label class="label">{{ t('weekMenuCuisine') }}<input v-model="cuisine" class="field" maxlength="60" :placeholder="t('weekMenuCuisineHint')" /></label>
        <label class="label">{{ t('weekMenuWishes') }}<textarea v-model="wishes" class="field" rows="2" maxlength="300" :placeholder="t('weekMenuWishesHint')" /></label>
        <div class="row" role="group" aria-labelledby="servings">
          <span id="servings" class="grow name">{{ t('weekMenuPeople') }}</span>
          <button class="icon-btn soft" type="button" :disabled="servings <= 1" :aria-label="t('decrease')" @click="servings--"><PhMinus :size="20" /></button>
          <output aria-live="polite">{{ servings }}</output>
          <button class="icon-btn soft" type="button" :disabled="servings >= MAX_SERVINGS" :aria-label="t('increase')" @click="servings++"><PhPlus :size="20" /></button>
        </div>
        <ErrorBlock :failure="error" />
        <button class="btn" :class="{ primary: !meals.length || unfinished }" :disabled="busy">{{ t(unfinished ? 'weekMenuContinue' : 'weekMenuGenerate') }}</button>
      </form>
      <div v-if="busy" class="spinner" role="status" />

      <template v-if="meals.length">
        <section v-for="{ day, meals: dayMeals } in days" :key="day" class="stack day">
          <h2>{{ weekday(day) }}</h2>
          <ul class="rows">
            <li v-for="meal in dayMeals" :key="meal.line" class="meal">
              <p class="small muted">{{ t(TYPES[meal.type]) }} · {{ t('weekMenuPortion', { size: quantityText(meal.portion, 'г') }) }}</p>
              <p class="name">{{ meal.title }}</p>
              <p class="small muted">{{ ingredients(meal) }}</p>
            </li>
          </ul>
        </section>

        <section v-for="{ title, items } in sections" :key="title" class="stack day">
          <h2>{{ t(title) }}</h2>
          <div class="rows">
            <label v-for="p in items" :key="p.key" class="line">
              <input type="checkbox" :checked="isSelected(p)" @change="toggle(p)" />
              <span class="grow">{{ p.name }}<br /><span class="small muted">{{ quantityText(p.quantity, p.unit) }} · {{ t('weekMenuDishes', { count: p.dishes }) }}</span></span>
            </label>
          </div>
        </section>

        <div class="center">
          <p class="small muted">{{ t('aiDisclaimer') }}</p>
          <button v-if="!reported" class="btn text report" type="button" @click="report"><PhFlag :size="16" />{{ t('chatReportAi') }}</button>
        </div>
        <div class="cta"><button class="btn primary" type="button" :disabled="busy || !selected.length" @click="picking = true">{{ t('recipeAddToListCta', { count: selected.length }) }}</button></div>
      </template>
    </template>
  </div>
  <ListPickerSheet v-if="picking" can-create @close="picking = false" @pick="add" @create="createFor" />
</template>

<style scoped>
.name { font-weight: 500; }
output { min-width: 32px; font-size: 1.25rem; font-weight: 500; text-align: center; }
.day { gap: 8px; margin-top: 8px; }
.meal { display: grid; gap: 2px; padding: 12px 16px; overflow-wrap: anywhere; }
.line { cursor: pointer; overflow-wrap: anywhere; }
.line input { flex: none; width: 24px; height: 24px; margin: 0; accent-color: var(--primary); }
.report { margin: 0 auto; color: var(--muted); font-size: 0.9375rem; font-weight: 400; }
.cta { position: sticky; z-index: 5; bottom: calc(72px + env(safe-area-inset-bottom)); margin: 0 -20px; padding: 12px 20px; background: var(--bg); }
.cta .btn { width: 100%; }
@media (min-width: 900px) { .cta { bottom: 0; padding-bottom: 24px; } }
</style>
