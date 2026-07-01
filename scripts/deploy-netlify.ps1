# Deploy SongOrderPage to Netlify (production)
# Reads Stripe secret from Apex api-uable-store .env (local only, not committed).

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$envSource = "C:\ABLE\api-uable-store\api-uable-store\.env"
if (-not (Test-Path $envSource)) {
    Write-Error "Missing $envSource"
}

$stripeSecret = $null
Get-Content $envSource | ForEach-Object {
    if ($_ -match '^STRIPE_SECRET_KEY=(.+)$') { $stripeSecret = $matches[1].Trim() }
}
if (-not $stripeSecret) {
    Write-Error "STRIPE_SECRET_KEY not found in $envSource"
}

Write-Host "Installing Netlify CLI..."
npm install netlify-cli --no-save 2>&1 | Out-Null

Write-Host "Deploying to Netlify (production)..."
$env:STRIPE_SECRET_KEY = $stripeSecret
$env:MERCHANT_EMAIL = "hempstar777@yahoo.ca"

npx netlify deploy --prod --dir=. --functions=netlify/functions --message "Song order page live"

Write-Host "If checkout fails, set STRIPE_SECRET_KEY and MERCHANT_EMAIL in Netlify site environment variables."
