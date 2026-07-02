# Deploy Harbor Song Collective to Netlify
# Run from anywhere - script always cd's to SongOrderPage root.

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

$machinePath = [System.Environment]::GetEnvironmentVariable("Path", "Machine")
$userPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
$env:Path = "$machinePath;$userPath"

$SiteName = "harbor-song-collective"
$LiveUrl = "https://harbor-song-collective.netlify.app"
$Netlify = Join-Path $Root "node_modules\.bin\netlify.cmd"
$script:NetlifyLastExit = 0

Write-Host "Harbor Song Collective - Netlify deploy"
Write-Host "Project: $Root"
Write-Host ""

function Ensure-NetlifyCli {
    if (Test-Path -LiteralPath $Netlify) {
        Write-Host "Netlify CLI ready."
        return
    }

    Write-Host "Installing Netlify CLI (first time only)..."
    if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
        throw "Node.js/npm not found. Install from https://nodejs.org then run: npm install"
    }

    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & npm.cmd install --no-audit --no-fund 2>&1 | Out-Null
    $ErrorActionPreference = $oldEap

    if (-not (Test-Path -LiteralPath $Netlify)) {
        throw "Netlify CLI missing after npm install. Run manually:`n  cd $Root`n  npm install"
    }
    Write-Host "Netlify CLI installed."
}

function Invoke-Netlify {
    param(
        [switch]$Quiet,
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Args
    )

    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"

    if ($Quiet) {
        & $Netlify @Args 2>&1 | Out-Null
    } else {
        & $Netlify @Args
    }

    $script:NetlifyLastExit = $LASTEXITCODE
    $ErrorActionPreference = $oldEap
}

Ensure-NetlifyCli

Invoke-Netlify -Quiet status
if ($NetlifyLastExit -ne 0) {
    Write-Host "Not logged in to Netlify. Run:"
    Write-Host "  cd $Root"
    Write-Host "  npx netlify-cli login"
    exit 1
}

Write-Host "Netlify account OK."

$envSource = "C:\ABLE\api-uable-store\api-uable-store\.env"
if (-not (Test-Path -LiteralPath $envSource)) {
    throw "Missing Stripe config at $envSource"
}

$stripeSecret = $null
$brevoKey = $null
$brevoSenderEmail = $null
$brevoSenderName = "Harbor Song Collective"
$webhookSecret = $null

Get-Content -LiteralPath $envSource | ForEach-Object {
    if ($_ -match '^STRIPE_SECRET_KEY=(.+)$') {
        $stripeSecret = $matches[1].Trim()
    }
    if ($_ -match '^BREVO_API_KEY=(.+)$') {
        $brevoKey = $matches[1].Trim()
    }
    if ($_ -match '^BREVO_SENDER_EMAIL=(.+)$') {
        $brevoSenderEmail = $matches[1].Trim()
    }
    if ($_ -match '^STRIPE_WEBHOOK_SECRET=(.+)$') {
        $val = $matches[1].Trim()
        if ($val -and $val -notmatch 'YOUR_WEBHOOK') {
            $webhookSecret = $val
        }
    }
}

if ([string]::IsNullOrWhiteSpace($stripeSecret)) {
    throw "STRIPE_SECRET_KEY not found in $envSource"
}

$stateFile = Join-Path $Root ".netlify\state.json"
if (-not (Test-Path -LiteralPath $stateFile)) {
    Write-Host "Creating and linking Netlify site: $SiteName ..."
    Invoke-Netlify deploy --prod --dir=. --functions=netlify/functions --site-name $SiteName
} else {
    Write-Host "Deploying to linked site..."
    Invoke-Netlify deploy --prod --dir=. --functions=netlify/functions
}

if ($NetlifyLastExit -ne 0) {
    Write-Host ""
    Write-Host "Deploy failed. Try:"
    Write-Host "  npx netlify-cli link --name $SiteName"
    exit 1
}

Write-Host ""
Write-Host "Setting server env vars..."
Invoke-Netlify -Quiet env:set STRIPE_SECRET_KEY $stripeSecret
if ($NetlifyLastExit -ne 0) {
    throw "Failed to set STRIPE_SECRET_KEY on Netlify."
}

Invoke-Netlify -Quiet env:set MERCHANT_EMAIL "hempstar777@yahoo.ca"
if ($NetlifyLastExit -ne 0) {
    throw "Failed to set MERCHANT_EMAIL on Netlify."
}

Invoke-Netlify -Quiet env:set BREVO_SENDER_NAME $brevoSenderName
if ($brevoSenderEmail) {
    Invoke-Netlify -Quiet env:set BREVO_SENDER_EMAIL $brevoSenderEmail
}
if ($brevoKey) {
    Invoke-Netlify -Quiet env:set BREVO_API_KEY $brevoKey
} else {
    Write-Host "Warning: BREVO_API_KEY not found - order emails will not send."
}

if ($webhookSecret) {
    Invoke-Netlify -Quiet env:set STRIPE_WEBHOOK_SECRET $webhookSecret
} else {
    Write-Host ""
    Write-Host "Webhook: add Stripe endpoint (one-time) then redeploy:"
    Write-Host "  URL: $LiveUrl/.netlify/functions/stripe-webhook"
    Write-Host "  Event: checkout.session.completed"
    Write-Host "  Copy signing secret to api .env as STRIPE_WEBHOOK_SECRET=whsec_..."
}

Write-Host "Env vars set."

Write-Host ""
Write-Host "Done."
Write-Host "Live: $LiveUrl"
Write-Host "Share that link - no custom domain required."
