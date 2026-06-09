#Requires -Version 5.1
<#
.SYNOPSIS
  راه‌اندازی GitLab، Registry، Runner و Portainer برای پروژه CI/CD
#>
param(
    [switch]$SkipRegistryCheck
)

$ErrorActionPreference = "Stop"
$InfraDir = Split-Path -Parent $PSScriptRoot
$ProjectRoot = Split-Path -Parent $InfraDir

Write-Host "=== CI/CD Infrastructure Setup ===" -ForegroundColor Cyan
Write-Host "Project root: $ProjectRoot"

# بررسی Docker
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker نصب نیست. ابتدا Docker Desktop را نصب کنید."
}
docker info | Out-Null
Write-Host "[OK] Docker در حال اجراست" -ForegroundColor Green

# بررسی insecure-registries
if (-not $SkipRegistryCheck) {
    Write-Host ""
    Write-Host "=== تنظیم Registry لوکال ===" -ForegroundColor Yellow
    Write-Host @"
در Docker Desktop این مسیر را باز کنید:
  Settings → Docker Engine

و مطمئن شوید این مقدار در JSON وجود دارد:
  "insecure-registries": ["localhost:5000", "host.docker.internal:5000"]

سپس Apply & Restart را بزنید.
"@ -ForegroundColor White
    $continue = Read-Host "آیا insecure-registries را تنظیم کردید؟ (y/n)"
    if ($continue -ne "y") {
        Write-Host "لطفاً ابتدا تنظیمات را انجام دهید و دوباره اجرا کنید." -ForegroundColor Red
        exit 1
    }
}

# بالا آوردن زیرساخت
Write-Host ""
Write-Host "=== Starting infrastructure containers ===" -ForegroundColor Cyan
Push-Location $InfraDir
docker compose -f docker-compose.infra.yml up -d
Pop-Location

Write-Host ""
Write-Host "[OK] Containers started" -ForegroundColor Green
Write-Host ""
Write-Host "=== آدرس‌ها ===" -ForegroundColor Cyan
Write-Host "  GitLab:    http://localhost:8929"
Write-Host "  Registry:  http://localhost:5000"
Write-Host "  Portainer: http://localhost:9010"
Write-Host "  SSH Git:   ssh://git@localhost:2222"
Write-Host ""
Write-Host "GitLab حدود ۳ تا ۵ دقیقه طول می‌کشد تا آماده شود." -ForegroundColor Yellow
Write-Host "رمز اولیه root را با این دستور بگیرید:" -ForegroundColor Yellow
Write-Host "  docker exec -it cicd-gitlab grep 'Password:' /etc/gitlab/initial_root_password" -ForegroundColor White
Write-Host ""
Write-Host "مراحل بعدی:" -ForegroundColor Cyan
Write-Host "  1. در GitLab یک پروژه جدید بسازید (مثلاً cicd-demo)"
Write-Host "  2. کد را push کنید"
Write-Host "  3. از Settings → CI/CD → Runners توکن registration را بگیرید"
Write-Host "  4. اجرا کنید: .\infra\scripts\register-runner.ps1 -RegistrationToken TOKEN"
