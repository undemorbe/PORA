<script setup lang="ts">
import AppLayout from './components/AppLayout.vue';
import LoginPage from './pages/LoginPage.vue';
import { restoreSession, session, signOut } from './session';
</script>

<template>
  <AppLayout v-if="session.status === 'signedIn'" />
  <LoginPage v-else-if="session.status === 'signedOut'" />
  <main v-else class="center">
    <p v-if="session.status === 'checking'" class="muted" aria-busy="true">Загрузка…</p>
    <section v-else-if="session.status === 'offline'" class="card login">
      <h1 role="alert">Сервер не отвечает</h1>
      <p class="muted">Вы остались в системе. Проверьте сеть и попробуйте ещё раз.</p>
      <button type="button" class="btn btn-primary" @click="restoreSession">Повторить</button>
    </section>
    <section v-else class="card login">
      <h1>Нет доступа</h1>
      <p class="muted">У этого аккаунта нет прав администратора.</p>
      <button type="button" class="btn" @click="signOut">Войти другим аккаунтом</button>
    </section>
  </main>
</template>
