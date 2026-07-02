# Harbor Song Collective

Independent custom song studio — public order page.  
No personal branding on the customer-facing site.

## Live site

Deploy to Netlify (recommended — neutral URL):

```
https://harbor-song-collective.netlify.app
```

## GitHub

```powershell
powershell -ExecutionPolicy Bypass -File scripts/create-github-repo.ps1
```

## Netlify deploy

```powershell
cd C:\ABLE\SongOrderPage
npm install
npx netlify-cli login
powershell -ExecutionPolicy Bypass -File scripts\deploy-netlify.ps1
```

Set in Netlify → Site settings → Environment variables:

- `STRIPE_SECRET_KEY` — your Stripe secret (server only)
- `MERCHANT_EMAIL` — where order notifications go (not shown on the public page)

## Share link

Use the Netlify URL in bios and ads. No custom domain required.

Stripe checkout shows **Harbor Song Collective** as the merchant product name.
