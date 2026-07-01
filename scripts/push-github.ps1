# Push SongOrderPage to GitHub (creates repo if gh is available)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location (Split-Path -Parent $Root)

if (-not (Test-Path ".git")) {
    git init
    git branch -M main
}

git add -A
git status

$msg = "Song order page — Stripe checkout + Netlify functions"
git commit -m $msg 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Nothing new to commit or commit failed."
}

$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) {
    gh repo create SongOrderPage --public --source=. --remote=origin --push 2>&1
} else {
    Write-Host "GitHub CLI (gh) not installed. Local git ready — add remote manually:"
    Write-Host "  git remote add origin https://github.com/YOUR_USER/SongOrderPage.git"
    Write-Host "  git push -u origin main"
}
