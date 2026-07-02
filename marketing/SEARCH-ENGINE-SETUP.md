# Search engine setup — Harbor Song Collective

**Site to register (root only):** `https://harbor-song-collective.netlify.app`  
**NOT** `/sitemap.xml` — that is only submitted *after* the site is verified.

---

## Bing Webmaster — what to choose

### Easiest: Import from Google (recommended if GSC is done)

1. On Bing welcome screen, click **Import** under “Already verified on Google Search Console?”
2. Sign in with the same Google account you used for Search Console
3. Select `harbor-song-collective.netlify.app` → done

### If Google is not set up yet: HTML Meta Tag

1. Click **Add a site** → enter: `harbor-song-collective.netlify.app` (no `https://`, no `/sitemap.xml`)
2. Choose **HTML Meta Tag** (not XML file unless you prefer)
3. Copy the full `<meta name="msvalidate.01" content="..." />` line Bing shows
4. Paste it in chat or add to `index.html` inside `<head>`, then run **deploy song page**
5. Back in Bing → **Verify**

### Alternative: XML file

1. Download **BingSiteAuth.xml**
2. Save as `C:\ABLE\SongOrderPage\BingSiteAuth.xml`
3. Deploy song page
4. Confirm it opens: `https://harbor-song-collective.netlify.app/BingSiteAuth.xml`
5. Click **Verify** in Bing

### DNS CNAME — only when you have a custom domain

Skip until `harborsong.com` (or similar) is live.

---

## Google Search Console (do this first if possible)

**Do NOT use “Domain” + DNS TXT** for `harbor-song-collective.netlify.app` — you cannot edit Netlify’s DNS.

1. Close the DNS verification window
2. **Add property** → choose **URL prefix** (not Domain)
3. Enter: `https://harbor-song-collective.netlify.app`
4. Verify with **HTML tag** — meta tag is already in `index.html` after deploy
5. **Sitemaps** → submit only: `sitemap.xml`

---

## After both are verified

Copy **only** what is in the box — never paste `C:\ABLE\` or any folder path.

### Bing Webmaster → Sitemaps → Submit sitemap

```
sitemap.xml
```

Or full URL:

```
https://harbor-song-collective.netlify.app/sitemap.xml
```

### Google Search Console → Sitemaps

**First:** top-left property must be **harbor-song-collective.netlify.app** (URL prefix).  
If you only see **uable.store**, click the property dropdown → **+ Add property** → URL prefix:

```
https://harbor-song-collective.netlify.app
```

Verify it (same Bing meta tag is already on the page), then under Sitemaps enter **only**:

```
sitemap.xml
```

| Engine | Property | Sitemap field |
|--------|----------|---------------|
| Google | `https://harbor-song-collective.netlify.app` | `sitemap.xml` |
| Bing | `harbor-song-collective.netlify.app` | `sitemap.xml` |

**Wrong (causes "Invalid feed url"):** `C:\ABLE\https://harbor-song-collective.netlify.app\sitemap.xml`

---

## About the flashing windows (Able promotion)

When you say **promote song page** or **complete song checklist**, Able runs a script that:

1. Copies promo text (no window)
2. Opens **2 browser tabs** — Google Search Console + Bing Webmaster

The large blue window was PowerShell running that script. Three small black flashes were **three** browser/cmd launches (now reduced to 2, hidden). Updated in `run-promotion.ps1`; Able 1.0.33+ hides the PowerShell window entirely.

Your checklist **succeeded** — everything with ✓ is working. The ○ lines are one-time manual steps in the browser (verify site + optional test order).
