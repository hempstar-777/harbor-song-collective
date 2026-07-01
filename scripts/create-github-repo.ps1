# Creates public GitHub repo and pushes Harbor Song Collective site

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Run first: gh auth login'
    exit 1
}

$repo = "harbor-song-collective"
$viewOk = $false
try {
    gh repo view "hempstar-777/$repo" *>$null
    $viewOk = ($LASTEXITCODE -eq 0)
} catch {
    $viewOk = $false
}

if (-not $viewOk) {
    if (git remote get-url origin 2>$null) {
        git remote remove origin
    }
    gh repo create $repo --public --source=. --remote=origin --description "Harbor Song Collective - custom song commissions"
    if ($LASTEXITCODE -ne 0) { exit 1 }
} else {
    git remote set-url origin "https://github.com/hempstar-777/$repo.git"
}

git add -A
git commit -m "Harbor Song Collective - professional rebrand" 2>$null
git push -u origin main

Write-Host ""
Write-Host "Repo: https://github.com/hempstar-777/$repo"
Write-Host "Next: netlify login, then run scripts/deploy-netlify.ps1"
