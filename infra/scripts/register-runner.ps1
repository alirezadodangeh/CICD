#Requires -Version 5.1
<#
.SYNOPSIS
  ثبت GitLab Runner در کانتینر cicd-runner
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$RegistrationToken
)

$ErrorActionPreference = "Stop"

Write-Host "=== Registering GitLab Runner ===" -ForegroundColor Cyan

$runnerExists = docker ps -a --filter "name=cicd-runner" --format "{{.Names}}"
if (-not $runnerExists) {
    Write-Error "کانتینر cicd-runner یافت نشد. ابتدا setup-infra.ps1 را اجرا کنید."
}

docker exec cicd-runner gitlab-runner register `
    --non-interactive `
    --url "http://gitlab:8929" `
    --registration-token $RegistrationToken `
    --executor "docker" `
    --docker-image "docker:24" `
    --description "cicd-local-runner" `
    --tag-list "docker,local" `
    --run-untagged="true" `
    --locked="false" `
    --docker-privileged="true" `
    --docker-volumes "/var/run/docker.sock:/var/run/docker.sock" `
    --docker-extra-hosts "host.docker.internal:host-gateway"

Write-Host ""
Write-Host "[OK] Runner registered successfully" -ForegroundColor Green
Write-Host "در GitLab → Settings → CI/CD → Runners باید runner سبز (online) باشد." -ForegroundColor Cyan
