#Requires -Version 5.1
<#
.SYNOPSIS
  پس از آماده شدن GitLab: ساخت پروژه، push کد، ثبت runner
#>
param(
    [string]$GitLabUrl = "http://localhost:8929",
    [string]$ProjectName = "cicd-demo",
    [string]$ProjectRoot = "D:\Project\1405\CICD"
)

$ErrorActionPreference = "Stop"

function Wait-GitLabReady {
    param([string]$Url, [int]$MaxMinutes = 15)
    $deadline = (Get-Date).AddMinutes($MaxMinutes)
    Write-Host "Waiting for GitLab at $Url ..."
    while ((Get-Date) -lt $deadline) {
        try {
            $r = Invoke-WebRequest -Uri "$Url/users/sign_in" -UseBasicParsing -TimeoutSec 10
            if ($r.StatusCode -eq 200) {
                Write-Host "[OK] GitLab is ready" -ForegroundColor Green
                return
            }
        } catch {}
        Start-Sleep -Seconds 15
        Write-Host "  still waiting..."
    }
    throw "GitLab did not become ready within $MaxMinutes minutes"
}

function Get-RootPassword {
    $out = docker exec cicd-gitlab cat /etc/gitlab/initial_root_password 2>$null
    if (-not $out) {
        throw "Could not read initial_root_password. Is cicd-gitlab running?"
    }
    $line = $out | Select-String "Password:"
    if (-not $line) { throw "Password line not found in initial_root_password" }
    return ($line -replace "Password:\s*", "").Trim()
}

Wait-GitLabReady -Url $GitLabUrl

$password = Get-RootPassword
Write-Host "Root password retrieved (check GitLab UI if login fails)" -ForegroundColor Yellow

$headers = @{
    "Content-Type" = "application/json"
}

# Create project via API
$projectBody = @{
    name = $ProjectName
    path = $ProjectName
    visibility = "private"
    initialize_with_readme = $false
} | ConvertTo-Json

try {
    $cred = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("root:$password"))
    $apiHeaders = $headers.Clone()
    $apiHeaders["Authorization"] = "Basic $cred"

    $existing = Invoke-RestMethod -Uri "$GitLabUrl/api/v4/projects?search=$ProjectName" -Headers $apiHeaders -Method Get
    if ($existing.Count -eq 0) {
        $project = Invoke-RestMethod -Uri "$GitLabUrl/api/v4/projects" -Headers $apiHeaders -Method Post -Body $projectBody
        Write-Host "[OK] Project created: $($project.web_url)" -ForegroundColor Green
    } else {
        $project = $existing[0]
        Write-Host "[OK] Project already exists: $($project.web_url)" -ForegroundColor Green
    }
} catch {
    Write-Warning "API project creation failed: $_"
    Write-Host "Create project manually in GitLab UI named '$ProjectName'" -ForegroundColor Yellow
    $project = @{ web_url = "$GitLabUrl/root/$ProjectName" }
}

# Git init and push
Push-Location $ProjectRoot
if (-not (Test-Path ".git")) {
    git init
    git branch -M main
}
git add .
git status
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    git commit -m "initial: vue + node cicd demo"
}
$remoteUrl = "$GitLabUrl/root/$ProjectName.git"
git remote remove origin 2>$null
git remote add origin $remoteUrl
Write-Host "Pushing to $remoteUrl (user: root)" -ForegroundColor Cyan
Write-Host "When prompted, password is the root password from GitLab" -ForegroundColor Yellow

# Try push with embedded credentials (local only)
$pushUrl = $GitLabUrl -replace "http://", "http://root:$([uri]::EscapeDataString($password))@"
git push -u "$($pushUrl)/root/$ProjectName.git" main --force 2>&1
Pop-Location

# Runner registration token (GitLab 15+ uses runner creation token)
Write-Host ""
Write-Host "=== Register Runner ===" -ForegroundColor Cyan
try {
    $runners = Invoke-RestMethod -Uri "$GitLabUrl/api/v4/user/runners?type=project_type" -Headers $apiHeaders -Method Get -ErrorAction SilentlyContinue
    $tokenResponse = Invoke-RestMethod -Uri "$GitLabUrl/api/v4/projects/$($project.id)/runners/registration_token" -Headers $apiHeaders -Method Get -ErrorAction SilentlyContinue
    if ($tokenResponse.token) {
        & "$ProjectRoot\infra\scripts\register-runner.ps1" -RegistrationToken $tokenResponse.token
    } else {
        Write-Host "Get runner token from: $($project.web_url)/-/settings/ci_cd" -ForegroundColor Yellow
        Write-Host "Then run: .\infra\scripts\register-runner.ps1 -RegistrationToken TOKEN" -ForegroundColor White
    }
} catch {
    Write-Host "Register runner manually from GitLab UI → Settings → CI/CD → Runners" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Green
Write-Host "GitLab:    $GitLabUrl"
Write-Host "Portainer: http://localhost:9010"
Write-Host "Project:   $($project.web_url)"
Write-Host "App:      http://localhost:8080 (after pipeline deploy)"
Write-Host "Guide:    http://localhost:8080/guide"
Write-Host "Root pwd: $password"
