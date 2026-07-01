# Run once after: gh auth login
# Creates public GitHub repo and pushes SongOrderPage

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User)

gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "Run first: gh auth login"
    exit 1
}

$exists = gh repo view hempstar-777/SongOrderPage 2>$null
if (-not $exists) {
    gh repo create SongOrderPage --public --source=. --remote=origin --description "Custom song order page — BARAYAHU ($25 / $100) — live at api.uable.store/songs"
} else {
    git remote set-url origin https://github.com/hempstar-777/SongOrderPage.git
}

git add -A
git commit -m "Song order page with SEO and live Stripe checkout" 2>$null
git push -u origin main

Write-Host ""
Write-Host "Repo: https://github.com/hempstar-777/SongOrderPage"
Write-Host "Live: https://api.uable.store/songs"
