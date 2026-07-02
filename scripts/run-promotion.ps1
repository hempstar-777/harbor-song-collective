# Harbor Song Collective — run promotion (no personal social required)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$LiveUrl = "https://harbor-song-collective.netlify.app"
$RotationFile = Join-Path $ProjectRoot "marketing\PROMO-ROTATION.md"

Write-Host "Harbor Song Collective - Promotion run" -ForegroundColor Cyan
Write-Host ""

# Pick promo block by day-of-year
$blocks = @()
if (Test-Path $RotationFile) {
    $raw = Get-Content -Raw -LiteralPath $RotationFile
    $parts = $raw -split '(?m)^---\s*$'
    foreach ($part in $parts) {
        $trim = $part.Trim()
        if ($trim -match 'https://harbor-song-collective') {
            $blocks += $trim
        }
    }
}

$promo = if ($blocks.Count -gt 0) {
    $idx = (Get-Date).DayOfYear % $blocks.Count
    $blocks[$idx]
} else {
    "Harbor Song Collective - complete custom songs from `$25.`n`n$LiveUrl"
}

Set-Clipboard -Value $promo
Write-Host "Copied today's brand promo to clipboard ($($blocks.Count) variants rotate daily)." -ForegroundColor Green

$sitemapSubmit = "sitemap.xml"
$sitemapFull = "$LiveUrl/sitemap.xml"
Write-Host ""
Write-Host "SITEMAP (copy this exactly - NO C:\ folder paths):" -ForegroundColor Yellow
Write-Host "  Bing + Google field: $sitemapSubmit" -ForegroundColor White
Write-Host "  Full URL (reference):  $sitemapFull" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Google: property must be harbor-song-collective.netlify.app (NOT uable.store)" -ForegroundColor Yellow

# Ping search engines (best-effort, no API key)
try {
    $sitemap = "$LiveUrl/sitemap.xml"
    Invoke-WebRequest -Uri $sitemap -UseBasicParsing -TimeoutSec 15 | Out-Null
    Write-Host "Sitemap reachable: $sitemap" -ForegroundColor Green
} catch {
    Write-Host "Sitemap check skipped: $_" -ForegroundColor Yellow
}

# Two browser tabs only (site verify + sitemap submit — not the sitemap URL as the "site")
$urls = @(
    "https://search.google.com/search-console",
    "https://www.bing.com/webmasters"
)

foreach ($u in $urls) {
    Start-Process $u
    Start-Sleep -Milliseconds 500
}

Write-Host ""
Write-Host "Opened Google Search Console + Bing Webmaster (submit sitemap once)." -ForegroundColor Cyan
Write-Host "Paste clipboard promo on brand accounts, partner emails, or gift forums." -ForegroundColor Cyan
Write-Host "Office guide: marketing\OFFICE-ORDER-GUIDE.md" -ForegroundColor DarkGray
Write-Host "Live: $LiveUrl" -ForegroundColor Green
