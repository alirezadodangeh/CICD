<template>
  <div>
    <div class="card">
      <h2>راهنمای CI/CD</h2>
      <p>
        این پروژه یک چرخه CI/CD پنج‌مرحله‌ای با
        <span class="badge">GitLab CI</span>
        <span class="badge">Docker</span>
        <span class="badge">Registry لوکال</span>
        <span class="badge">Portainer</span>
        دارد.
      </p>
    </div>

    <div class="card">
      <h2>پیش‌نیازها و آدرس‌ها</h2>
      <ul>
        <li>Docker Desktop نصب و در حال اجرا باشد</li>
        <li>حداقل ۴GB RAM آزاد (ترجیحاً ۸GB) برای GitLab</li>
        <li>GitLab: <code>http://localhost:8929</code></li>
        <li>Registry: <code>localhost:5000</code></li>
        <li>Portainer: <code>http://localhost:9010</code> (مدیریت کانتینرها از UI)</li>
        <li>اپلیکیشن: <code>http://localhost:8080</code></li>
        <li>API مستقیم: <code>http://localhost:3001/api/health</code> (پورت 3001 به‌خاطر تداخل با Grafana)</li>
        <li>نسخه API (مستقیم): <code>http://localhost:3001/api/version</code></li>
        <li>نسخه API (از طریق اپ): <code>http://localhost:8080/api/version</code></li>
        <li>Health با نسخه: <code>http://localhost:3001/api/health</code> → <code>{"status":"ok","version":"1.0.0"}</code></li>
        <li>نسخه کلاینت: در نوار بالا و صفحه خانه نمایش داده می‌شود (از <code>client/package.json</code>)</li>
      </ul>
    </div>

    <div class="card">
      <h2>مراحل پایپلاین</h2>
      <ol>
        <li><strong>lint</strong> — بررسی کد client و server</li>
        <li><strong>test</strong> — اجرای تست‌های واحد</li>
        <li><strong>build</strong> — ساخت Docker image</li>
        <li><strong>push</strong> — ارسال image به registry لوکال (فقط branch اصلی)</li>
        <li><strong>deploy</strong> — استقرار با docker compose (فقط branch اصلی)</li>
      </ol>
    </div>

    <div class="card">
      <h2>تست فقط CI</h2>
      <p>با push به branch غیر از <code>main</code>، فقط مراحل lint، test و build اجرا می‌شوند.</p>
      <pre>git checkout -b feature/test-ci
# یک تغییر کوچک انجام دهید
git add .
git commit -m "test: CI only pipeline"
git push origin feature/test-ci</pre>
      <p>یا از GitLab UI با متغیر <code>CI_ONLY=true</code> روی branch اصلی:</p>
      <pre>GitLab → CI/CD → Pipelines → Run pipeline
Variable: CI_ONLY = true</pre>
      <p><strong>انتظار:</strong> lint ✓ test ✓ build ✓ — بدون push و deploy</p>
    </div>

    <div class="card">
      <h2>تست فقط CD</h2>
      <p>برای تست deploy بدون اجرای lint/test/build، متغیر <code>CD_ONLY=true</code> بگذارید.</p>
      <pre>GitLab → CI/CD → Pipelines → Run pipeline
Branch: main
Variable: CD_ONLY = true</pre>
      <p><strong>انتظار:</strong> فقط job مربوط به deploy اجرا شود و اپ روی پورت 8080 به‌روز شود.</p>
      <p><strong>توجه:</strong> imageها باید قبلاً در registry موجود باشند (حداقل یک بار CI کامل روی main اجرا شده باشد).</p>
    </div>

    <div class="card">
      <h2>تست کل چرخه CI/CD</h2>
      <pre>git checkout main
git merge feature/test-ci
git push origin main</pre>
      <p><strong>انتظار:</strong> همه ۵ مرحله اجرا شود → image در registry → اپلیکیشن روی <code>:8080</code> به‌روز شود.</p>
    </div>

    <div class="card">
      <h2>چک‌لیست تأیید موفقیت</h2>
      <ul>
        <li>در GitLab → Pipelines همه jobهای مورد انتظار سبز (passed) باشند</li>
        <li>در Registry: <code>docker pull localhost:5000/cicd-demo-client:latest</code> موفق باشد</li>
        <li><code>curl http://localhost:3001/api/health</code> پاسخ <code>{"status":"ok","version":"..."}</code> بدهد</li>
        <li><code>curl http://localhost:3001/api/version</code> پاسخ <code>{"version":"..."}</code> بدهد</li>
        <li>صفحه خانه پیام «سلام از API!» را نمایش دهد</li>
        <li><code>docker compose ps</code> هر دو سرویس client و api در حالت running باشند</li>
        <li>در Portainer همه کانتینرهای زیرساخت و اپ (gitlab، registry، runner، api، client) running باشند</li>
      </ul>
    </div>

    <div class="card">
      <h2>مدیریت کانتینرها با Portainer</h2>
      <p>
        بعد از اجرای <code>setup-infra.ps1</code>، Portainer به‌صورت خودکار بالا می‌آید.
        آدرس: <code>http://localhost:9010</code> (پورت host؛ داخل کانتینر روی 9000 است)
      </p>
      <p>برای به‌روزرسانی یا راه‌اندازی مجدد فقط Portainer:</p>
      <pre>cd infra
docker compose -f docker-compose.infra.yml up -d portainer</pre>
      <p><strong>اولین ورود:</strong></p>
      <ol>
        <li>باز کردن <code>http://localhost:9010</code></li>
        <li>ساختن admin user (نام کاربری و رمز)</li>
        <li>انتخاب محیط <strong>Get Started</strong> → <strong>Docker (local)</strong></li>
      </ol>
      <ul>
        <li>مشاهده وضعیت، لاگ و restart کانتینرها (مثلاً <code>cicd-portainer</code>، <code>cicd-gitlab</code>)</li>
        <li>بررسی imageها و volumeهای Registry و GitLab</li>
        <li>دیباگ سریع وقتی deploy یا pipeline مشکل دارد</li>
      </ul>
    </div>

    <div class="card">
      <h2>راه‌اندازی اولیه زیرساخت</h2>
      <pre>cd infra
.\scripts\setup-infra.ps1
# صبر ۳-۵ دقیقه برای GitLab
.\scripts\register-runner.ps1 -RegistrationToken "TOKEN_FROM_GITLAB"</pre>
      <p>جزئیات بیشتر در فایل <code>README.md</code> ریشه پروژه.</p>
    </div>
  </div>
</template>
