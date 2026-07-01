# Custom Song Order Page — Setup (5 steps)

Order page for **BARAYAHU** — $25 Event Song · $100 Full Hit  
Merchant email: **hempstar777@yahoo.ca**

---

## Step 1 — Stripe products (one time)

1. Log in to [Stripe Dashboard](https://dashboard.stripe.com)
2. **Products → Add product**
   - **Event Song** — $25 USD — one-time payment → copy **Price ID** (`price_...`)
   - **Full Hit** — $100 USD — one-time payment → copy **Price ID** (`price_...`)
3. **Developers → API keys** — copy:
   - Publishable key `pk_live_...`
   - Secret key `sk_live_...` (never put in HTML)

---

## Step 2 — Deploy to Netlify (free)

1. Go to [app.netlify.com](https://app.netlify.com) → **Add new site → Deploy manually**
2. Drag the entire `SongOrderPage` folder onto the page
3. Site Settings → **Environment variables** → add:

| Variable | Value |
|----------|--------|
| `STRIPE_SECRET_KEY` | `sk_live_...` from vault |
| `STRIPE_PRICE_EVENT` | `price_...` for $25 |
| `STRIPE_PRICE_HIT` | `price_...` for $100 |
| `MERCHANT_EMAIL` | `hempstar777@yahoo.ca` |

4. **Deploys → Trigger deploy** (after adding env vars)

---

## Step 3 — Get order emails

Stripe automatically emails **you** (account owner) on each payment.

To see order details (occasion, recipient, notes):
- Stripe Dashboard → **Payments** → click payment → **Metadata**

Optional: Settings → **Notifications** → enable payment emails.

---

## Step 4 — Test before going live

1. Use Stripe **test keys** first (`sk_test_`, test price IDs)
2. Netlify → open your site URL
3. Fill form → pay with test card `4242 4242 4242 4242`
4. Confirm success page + payment in Stripe

Switch env vars to **live** keys when ready.

---

## Step 5 — Share your link

Your live URL looks like: `https://your-name.netlify.app`

Add custom domain in Netlify if you have one.

---

## Local preview (optional)

```bash
cd C:\ABLE\SongOrderPage
npm install -g netlify-cli
cd netlify/functions && npm install && cd ../..
netlify dev
```

Set env vars in `.env` file (see `.env.example`).

---

## Keys from Able vault

In Able (vault unlocked):
- `get stripe secret from vault`
- `get stripe publishable from vault`

Store in vault as:
- Category **credentials** or **ai_keys**
- Labels: `stripe secret key`, `stripe publishable key`

**Never** commit secret keys to git.
