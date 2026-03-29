# Usage (در پوشهٔ پروژه در PowerShell):
#   .\PushToGitHub.ps1 -RemoteUrl "https://github.com/YOUR_USERNAME/ArrowPuzzle.git"
#
# قبلش: Git نصب کن — https://git-scm.com/download/win
# در GitHub: New repository → اسم مثلاً ArrowPuzzle → بدون README (خالی)
# برای HTTPS اولین push معمولاً رمز GitHub قبول نمی‌کند؛ از Personal Access Token استفاده کن:
#   GitHub → Settings → Developer settings → Personal access tokens

param(
    [Parameter(Mandatory = $true)]
    [string] $RemoteUrl
)

$ErrorActionPreference = "Stop"
$ProjectRoot = $PSScriptRoot

$gitCandidates = @(
    "git",
    "$env:ProgramFiles\Git\bin\git.exe",
    "$env:ProgramFiles\Git\cmd\git.exe",
    "${env:ProgramFiles(x86)}\Git\bin\git.exe"
)

$git = $null
foreach ($c in $gitCandidates) {
    if ($c -eq "git") {
        try {
            $null = Get-Command git -ErrorAction Stop
            $git = "git"
            break
        }
        catch { }
    }
    elseif (Test-Path $c) {
        $git = $c
        break
    }
}

if (-not $git) {
    Write-Host "Git پیدا نشد. نصب کن: https://git-scm.com/download/win" -ForegroundColor Red
    Write-Host "بعد دوباره این اسکریپت را اجرا کن." -ForegroundColor Yellow
    exit 1
}

Set-Location $ProjectRoot
Write-Host "Using: $git" -ForegroundColor Cyan

if (-not (Test-Path ".git")) {
    & $git init
}

& $git config user.name 2>$null
if ($LASTEXITCODE -ne 0 -or -not (& $git config user.name)) {
    Write-Host "برای commit لازم است نام و ایمیل Git ست شود:" -ForegroundColor Yellow
    $n = Read-Host "user.name (مثلاً sadra)"
    $e = Read-Host "user.email"
    & $git config user.name $n
    & $git config user.email $e
}

& $git add -A
& $git status

$msg = "Arrow Puzzle: Unity gameplay, levels, HUD, sprites"
& $git commit -m $msg 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "اگر گفت 'nothing to commit' یعنی قبلاً همه چیز commit شده." -ForegroundColor Yellow
}

$hasOrigin = & $git remote get-url origin 2>$null
if ($LASTEXITCODE -ne 0) {
    & $git remote add origin $RemoteUrl
}
else {
    & $git remote set-url origin $RemoteUrl
}

& $git branch -M main 2>$null
Write-Host "`nدر حال push به $RemoteUrl ..." -ForegroundColor Cyan
Write-Host "اگر پسورد خواست، از GitHub → Token به‌جای رمز استفاده کن.`n" -ForegroundColor Yellow
& $git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "`nPush موفق بود." -ForegroundColor Green
}
