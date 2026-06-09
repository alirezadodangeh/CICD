<template>
  <div>
    <div class="card">
      <h2>ابزارهای پروژه</h2>
      <p>خلاصه‌ای از تکنولوژی‌ها و سرویس‌هایی که در این پروژه نمونه CI/CD استفاده شده‌اند.</p>
    </div>

    <div class="card">
      <h2>اپلیکیشن</h2>
      <div class="tool-grid">
        <div v-for="tool in appTools" :key="tool.name" class="tool-item">
          <h3>{{ tool.name }}</h3>
          <p>{{ tool.desc }}</p>
          <span class="badge">{{ tool.role }}</span>
        </div>
      </div>
    </div>

    <div class="card">
      <h2>CI/CD و زیرساخت</h2>
      <div class="tool-grid">
        <div v-for="tool in cicdTools" :key="tool.name" class="tool-item">
          <h3>{{ tool.name }}</h3>
          <p>{{ tool.desc }}</p>
          <span class="badge">{{ tool.role }}</span>
        </div>
      </div>
    </div>

    <div class="card">
      <h2>تست و کیفیت کد</h2>
      <div class="tool-grid">
        <div v-for="tool in testTools" :key="tool.name" class="tool-item">
          <h3>{{ tool.name }}</h3>
          <p>{{ tool.desc }}</p>
          <span class="badge">{{ tool.role }}</span>
        </div>
      </div>
    </div>

    <div class="card">
      <h2>دسترسی سریع به سرویس‌ها</h2>
      <ul class="service-list">
        <li v-for="svc in services" :key="svc.name">
          <strong>{{ svc.name }}</strong> —
          <a :href="svc.url" target="_blank" rel="noopener">{{ svc.url }}</a>
          <span class="svc-desc">({{ svc.desc }})</span>
        </li>
      </ul>
    </div>

    <div class="card">
      <h2>جریان کلی</h2>
      <p class="flow-text">
        کد در <strong>GitLab</strong> push می‌شود → <strong>GitLab CI</strong> پایپلاین را اجرا می‌کند
        → <strong>Runner</strong> jobها را انجام می‌دهد → imageها در <strong>Registry</strong> ذخیره می‌شوند
        → <strong>Docker Compose</strong> اپ را با <strong>Vue + nginx</strong> و <strong>Express</strong> بالا می‌آورد
        → با <strong>Portainer</strong> همه کانتینرها از یک UI قابل مشاهده و مدیریت‌اند.
      </p>
    </div>
  </div>
</template>

<script setup>
const appTools = [
  {
    name: 'Vue 3',
    role: 'Frontend',
    desc: 'فریم‌ورک رابط کاربری. صفحات خانه، راهنما و ابزارها با آن ساخته شده‌اند.',
  },
  {
    name: 'Vite',
    role: 'Build Tool',
    desc: 'ابزار توسعه و build سریع کلاینت. در dev سرعت بالا و در production فایل‌های بهینه تولید می‌کند.',
  },
  {
    name: 'Vue Router',
    role: 'Routing',
    desc: 'مدیریت مسیرها بین صفحات مختلف اپ (/ ، /guide ، /tools).',
  },
  {
    name: 'Express',
    role: 'Backend',
    desc: 'وب‌سرویس Node.js با endpointهای health و message. منطق API پشت کلاینت است.',
  },
  {
    name: 'Node.js',
    role: 'Runtime',
    desc: 'محیط اجرای سرور API و اجرای تست‌های backend.',
  },
  {
    name: 'nginx',
    role: 'Web Server',
    desc: 'در production فایل‌های Vue را سرو می‌کند و درخواست‌های /api را به Express پروکسی می‌کند.',
  },
];

const cicdTools = [
  {
    name: 'GitLab CE',
    role: 'Git + CI Server',
    desc: 'میزبان کد، مدیریت branch، و رابط گرافیکی pipeline. روی پورت 8929 اجرا می‌شود.',
  },
  {
    name: 'GitLab CI',
    role: 'Pipeline',
    desc: 'فایل .gitlab-ci.yml مراحل lint، test، build، push و deploy را تعریف می‌کند.',
  },
  {
    name: 'GitLab Runner',
    role: 'Job Executor',
    desc: 'jobهای pipeline را روی ماشین شما اجرا می‌کند. در این پروژه با shell executor و Docker CLI کار می‌کند.',
  },
  {
    name: 'Docker',
    role: 'Container',
    desc: 'image اپلیکیشن و زیرساخت (GitLab، Registry، Runner، Portainer) را در کانتینر اجرا می‌کند.',
  },
  {
    name: 'Portainer CE',
    role: 'Container UI',
    desc: 'رابط گرافیکی مدیریت Docker روی پورت 9010. کانتینر cicd-portainer؛ در اولین ورود admin بسازید و Docker (local) را انتخاب کنید.',
  },
  {
    name: 'Docker Registry',
    role: 'Image Storage',
    desc: 'imageهای build شده (client و api) را روی پورت 5000 نگه می‌دارد تا deploy از آن pull کند.',
  },
  {
    name: 'Docker Compose',
    role: 'Orchestration',
    desc: 'سرویس‌های api و client را با یک دستور up هماهنگ و deploy می‌کند.',
  },
];

const services = [
  { name: 'GitLab', url: 'http://localhost:8929', desc: 'کد و pipeline' },
  { name: 'Registry', url: 'http://localhost:5000', desc: 'ذخیره imageها' },
  { name: 'Portainer', url: 'http://localhost:9010', desc: 'مدیریت کانتینرها' },
  { name: 'اپلیکیشن', url: 'http://localhost:8080', desc: 'Vue + API' },
  { name: 'API Health', url: 'http://localhost:3001/api/health', desc: 'وضعیت سرور' },
];

const testTools = [
  {
    name: 'Vitest',
    role: 'Client Test',
    desc: 'تست واحد کامپوننت‌های Vue (مثلاً صفحه Home) در مرحله test پایپلاین.',
  },
  {
    name: 'supertest',
    role: 'API Test',
    desc: 'تست HTTP endpointهای Express بدون نیاز به بالا آوردن سرور واقعی.',
  },
  {
    name: 'Node Test Runner',
    role: 'Test Runner',
    desc: 'اجراکننده built-in تست‌های server با دستور npm test.',
  },
];
</script>

<style scoped>
.tool-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 1rem;
  margin-top: 0.5rem;
}

.tool-item {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 1rem;
}

.tool-item h3 {
  margin-bottom: 0.4rem;
  color: #4f46e5;
  font-size: 1.05rem;
}

.tool-item p {
  font-size: 0.9rem;
  color: #475569;
  margin-bottom: 0.6rem;
}

.flow-text {
  line-height: 1.8;
  color: #334155;
}

.service-list {
  list-style: none;
  padding: 0;
  margin: 0.5rem 0 0;
}

.service-list li {
  padding: 0.45rem 0;
  border-bottom: 1px solid #e2e8f0;
  font-size: 0.95rem;
}

.service-list li:last-child {
  border-bottom: none;
}

.service-list a {
  color: #4f46e5;
  text-decoration: none;
}

.service-list a:hover {
  text-decoration: underline;
}

.svc-desc {
  color: #64748b;
  font-size: 0.85rem;
}
</style>
