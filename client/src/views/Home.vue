<template>
  <div class="card">
    <h2>صفحه اصلی</h2>
    <p>این یک پروژه نمونه Vue + Node.js برای یادگیری CI/CD است.</p>
  </div>

  <div class="card">
    <h2>نسخه‌ها</h2>
    <p>کلاینت: <span class="badge">v{{ appVersion }}</span></p>
    <p v-if="loading">API: در حال بارگذاری...</p>
    <p v-else-if="error" class="status-error">API: خطا در دریافت نسخه</p>
    <p v-else>API: <span class="badge">v{{ apiVersion }}</span></p>
  </div>

  <div class="card">
    <h2>وضعیت API</h2>
    <p v-if="loading">در حال بارگذاری...</p>
    <p v-else-if="error" class="status-error">خطا: {{ error }}</p>
    <template v-else>
      <p>
        Health:
        <span :class="health === 'ok' ? 'status-ok' : 'status-error'">{{ health }}</span>
      </p>
      <p>پیام API: <strong>{{ message }}</strong></p>
    </template>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';

const appVersion = __APP_VERSION__;
const loading = ref(true);
const error = ref('');
const health = ref('');
const message = ref('');
const apiVersion = ref('');

const apiBase = import.meta.env.VITE_API_URL || '/api';

onMounted(async () => {
  try {
    const [healthRes, messageRes, versionRes] = await Promise.all([
      fetch(`${apiBase}/health`),
      fetch(`${apiBase}/message`),
      fetch(`${apiBase}/version`),
    ]);

    if (!healthRes.ok || !messageRes.ok || !versionRes.ok) {
      throw new Error('پاسخ API ناموفق بود');
    }

    const healthData = await healthRes.json();
    const messageData = await messageRes.json();
    const versionData = await versionRes.json();

    health.value = healthData.status;
    message.value = messageData.message;
    apiVersion.value = versionData.version;
  } catch (e) {
    error.value = e.message;
  } finally {
    loading.value = false;
  }
});
</script>
