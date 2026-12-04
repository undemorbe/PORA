<script setup lang="ts">
import { PERIODS, usePeriod } from '../period';
import { SECTIONS } from '../router';
import { session, signOut } from '../session';

const { days, setDays } = usePeriod();
</script>

<template>
  <div class="shell">
    <nav class="sidebar" aria-label="Разделы">
      <div class="brand">Pora · Админка</div>
      <RouterLink
        v-for="section in SECTIONS"
        :key="section.path"
        :to="{ path: section.path, query: $route.query }"
        class="nav-link"
        :active-class="section.path === '/' ? '' : 'active'"
        exact-active-class="active"
      >
        {{ section.label }}
      </RouterLink>
      <div class="sidebar-foot">
        <span>{{ session.me?.email }}</span>
        <button type="button" class="btn" @click="signOut">Выйти</button>
      </div>
    </nav>
    <main class="main">
      <div v-if="$route.meta.period" class="topbar">
        <div class="segmented" role="group" aria-label="Период">
          <button v-for="n in PERIODS" :key="n" type="button" :aria-pressed="days === n" @click="setDays(n)">
            {{ n }} дней
          </button>
        </div>
      </div>
      <RouterView />
    </main>
  </div>
</template>
