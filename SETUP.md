# Harbor Song Collective — Setup

Custom song order page. Public brand: **Harbor Song Collective** (no personal names on the site).

## Prices

- **Moment Song** — $25  
- **Studio Production** — $100  

Order notifications go to your private merchant email (set in Netlify env only).

## 1. GitHub

```powershell
gh auth login
powershell -ExecutionPolicy Bypass -File scripts/create-github-repo.ps1
```

## 2. Netlify

```powershell
npx netlify login
powershell -ExecutionPolicy Bypass -File scripts/deploy-netlify.ps1
```

Site settings → **Environment variables**:

| Variable | Value |
|----------|--------|
| `STRIPE_SECRET_KEY` | `sk_live_...` (server only) |
| `MERCHANT_EMAIL` | your private inbox for order alerts |

## 3. Stripe (optional polish)

Dashboard → **Settings → Business details** → set business name to **Harbor Song Collective** so receipts and checkout show the studio name.

## 4. Share

Use your Netlify URL (e.g. `https://harborsongcollective.netlify.app`) in bios, posts, and ads. Custom domain is optional later.

## Local preview

```powershell
cd C:\ABLE\SongOrderPage
npx serve .
```

Checkout requires the Netlify function in production (or `netlify dev` locally).
