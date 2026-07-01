# Custom Song Order — BARAYAHU

Order page for custom songs ($25 Event Song · $100 Full Hit).  
**Live URL:** https://api.uable.store/songs

## Stack

- Static HTML/CSS/JS
- Stripe Checkout via Apex API (`POST /api/songs/checkout`)
- Orders email **hempstar777@yahoo.ca** on payment (Stripe webhook)

## Local preview

Open `index.html` in a browser, or:

```bash
npx serve .
```

Checkout only works against the live API (CORS enabled).

## Deploy

Production is hosted on **api.uable.store** (see `api-uable-store` repo, `/songs` route).  
Optional Netlify mirror: run `scripts/deploy-netlify.ps1` after `netlify login`.

## Share link

No custom domain required. Share:

```
https://api.uable.store/songs
```
