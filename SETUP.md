# Harbor Song Collective — Setup

Custom song order page. Public brand: **Harbor Song Collective** (no personal names on the site).

We produce the **complete song** — written, professionally sung, and delivered.

## Prices

- **Moment Song** — $25  
- **Studio Production** — $100  

## 1. Deploy

```powershell
cd C:\ABLE\SongOrderPage
npm install
npx netlify-cli login
.\deploy.bat
```

## 2. Stripe webhook (order emails — one-time)

1. Stripe Dashboard → **Developers → Webhooks → Add endpoint**
2. URL:

   `https://harbor-song-collective.netlify.app/.netlify/functions/stripe-webhook`

3. Event: **checkout.session.completed**
4. Copy the **Signing secret** (`whsec_...`)
5. Add to `C:\ABLE\api-uable-store\api-uable-store\.env`:

   `STRIPE_WEBHOOK_SECRET=whsec_...`

6. Run `.\deploy.bat` again (pushes secret + redeploys functions)

When a customer pays, you get an email with tier, occasion, recipient, story, and customer email. The customer gets a confirmation email too.

## 3. Env vars (set automatically by deploy script)

| Variable | Purpose |
|----------|---------|
| `STRIPE_SECRET_KEY` | Checkout |
| `STRIPE_WEBHOOK_SECRET` | Order email webhook |
| `MERCHANT_EMAIL` | Your private inbox for new orders |
| `BREVO_API_KEY` | Sends emails (from Apex `.env`) |
| `BREVO_SENDER_NAME` | Harbor Song Collective |
| `BREVO_SENDER_EMAIL` | Verified sender in Brevo |

## 4. Stripe branding

Dashboard → **Settings → Business details** → business name **Harbor Song Collective**

## 5. Share

Live URL: **https://harbor-song-collective.netlify.app**

Promo copy: see `marketing/PROMO.md`

## Local preview

```powershell
cd C:\ABLE\SongOrderPage
npx serve .
```

Checkout and webhooks require production Netlify (or `netlify dev` locally).
