# Deploy Harbor Song Collective to Netlify (neutral brand, no Able/uable URLs)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

$envSource = "C:\ABLE\api-uable-store\api-uable-store\.env"
if (-not (Test-Path $envSource)) {
    Write-Error "Missing Stripe config at $envSource"
}

$stripeSecret = $null
Get-Content $envSource | ForEach-Object {
    if ($_ -match '^STRIPE_SECRET_KEY=(.+)$') { $stripeSecret = $matches[1].Trim() }
}
if (-not $stripeSecret) {
    Write-Error "STRIPE_SECRET_KEY not found"
}

npm install netlify-cli --no-save 2>&1 | Out-Null

Write-Host "Deploying to Netlify..."
$deploy = npx netlify deploy --prod --dir=. --functions=netlify/functions --site harbor-song-collective 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "First deploy may need: npx netlify login"
    Write-Host "Then: npx netlify sites:create --name harbor-song-collective"
    npx netlify deploy --prod --dir=. --functions=netlify/functions
}

npx netlify env:set STRIPE_SECRET_KEY $stripeSecret 2>$null
npx netlify env:set MERCHANT_EMAIL "hempstar777@yahoo.ca" 2>$null

Write-Host "Live URL: https://harborsongcollective.netlify.app (or URL shown above)"
