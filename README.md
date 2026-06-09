# پروژه نمونه Vue + Node.js با CI/CD

پروژه آموزشی برای یادگیری چرخه CI/CD با Vue 3، Express، GitLab self-hosted، Docker و Registry لوکال.

## ساختار

```
CICD/
├── client/          # Vue 3 + Vite (پورت 8080)
├── server/          # Express API (پورت 3001 روی host)
├── infra/           # GitLab + Registry + Runner
├── docker-compose.yml
└── .gitlab-ci.yml   # پایپلاین ۵ مرحله‌ای
```

## پیش‌نیازها

- **Docker Desktop** (Windows) — نصب و در حال اجرا
- **Git** — برای push به GitLab
- **RAM** — حداقل ۴GB آزاد (ترجیحاً ۸GB) برای GitLab CE
- **PowerShell** — برای اسکریپت‌های راه‌اندازی

## راه‌اندازی سریع

### ۱. تنظیم Registry در Docker Desktop

`Settings → Docker Engine` و این را اضافه کنید:

```json
{
  "insecure-registries": ["localhost:5000", "host.docker.internal:5000"]
}
```

سپس **Apply & Restart**.

### ۲. بالا آوردن زیرساخت CI/CD

```powershell
cd D:\Project\1405\CICD
.\infra\scripts\setup-infra.ps1
```

صبر کنید تا GitLab آماده شود (~۳–۵ دقیقه).

رمز root:

```powershell
docker exec -it cicd-gitlab grep 'Password:' /etc/gitlab/initial_root_password
```

ورود: http://localhost:8929 — کاربر `root`

### ۳. ساخت پروژه در GitLab

1. New project → Create blank project → نام: `cicd-demo`
2. در سیستم لوکال:

```powershell
cd D:\Project\1405\CICD
git init
git add .
git commit -m "initial: vue + node cicd demo"
git remote add origin http://localhost:8929/root/cicd-demo.git
git branch -M main
git push -u origin main
```

### ۴. ثبت GitLab Runner

از `Settings → CI/CD → Runners → New project runner` توکن را بگیرید:

```powershell
.\infra\scripts\register-runner.ps1 -RegistrationToken "YOUR_TOKEN"
```

### ۵. مشاهده پایپلاین

`CI/CD → Pipelines` — اولین push به `main` کل چرخه را اجرا می‌کند.

اپلیکیشن: http://localhost:8080  
راهنمای فارسی: http://localhost:8080/guide

## پایپلاین CI/CD

| Stage | Jobها | شرط اجرا |
|-------|-------|----------|
| lint | lint:client, lint:server | همه branchها (مگر CD_ONLY) |
| test | test:client, test:server | همه branchها (مگر CD_ONLY) |
| build | build:client, build:server | همه branchها (مگر CD_ONLY) |
| push | push:images | فقط `main` (مگر CI_ONLY یا CD_ONLY) |
| deploy | deploy:local | `main` خودکار یا CD_ONLY=true |

## تست جداگانه

### فقط CI

```powershell
git checkout -b feature/test-ci
# تغییر کوچک
git add . && git commit -m "test: ci only"
git push origin feature/test-ci
```

### فقط CD

GitLab → Run pipeline → Branch: `main` → Variable: `CD_ONLY` = `true`

### کل چرخه

```powershell
git checkout main
git merge feature/test-ci
git push origin main
```

## توسعه لوکال (بدون Docker)

```powershell
# Terminal 1 — API
cd server
npm install
npm run dev

# Terminal 2 — Client
cd client
npm install
npm run dev
```

Client: http://localhost:5173 (پروکسی به API در dev اختیاری است)

## تست‌ها

```powershell
cd server && npm install && npm test
cd client && npm install && npm test
```

## توقف زیرساخت

```powershell
cd infra
docker compose -f docker-compose.infra.yml down
```

برای پاک کردن کامل داده‌های GitLab:

```powershell
docker compose -f docker-compose.infra.yml down -v
```

## عیب‌یابی

| مشکل | راه‌حل |
|------|--------|
| GitLab بالا نمی‌آید | RAM بیشتر اختصاص دهید؛ `docker logs cicd-gitlab` |
| push image خطا می‌دهد | `insecure-registries` را چک کنید |
| Runner offline است | `docker logs cicd-runner` و ثبت مجدد runner |
| صفحه خانه API نشان نمی‌دهد | `docker compose ps` و `curl localhost:3001/api/health` |
| Runner offline است | `infra/runner-config.toml` را چک کنید؛ `docker restart cicd-runner` |
