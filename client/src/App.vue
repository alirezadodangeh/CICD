<template>
  <nav>
    <router-link to="/">خانه</router-link>
    <router-link to="/guide">راهنمای CI/CD</router-link>
    <router-link to="/tools">ابزارها</router-link>
    <span class="brand">CI/CD Demo</span>
    <span class="version-badge" title="نسخه کلاینت">v{{ appVersion }}</span>
  </nav>
  <main class="container">
    <router-view />
  </main>
</template>

<script setup>
const appVersion = __APP_VERSION__;
</script>
