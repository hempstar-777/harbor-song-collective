const BREVO_KEY = process.env.BREVO_API_KEY;
const SENDER_EMAIL = process.env.BREVO_SENDER_EMAIL || "hello@uable.store";
const SENDER_NAME = process.env.BREVO_SENDER_NAME || "Harbor Song Collective";

async function sendEmail(to, subject, htmlContent) {
  if (!BREVO_KEY) {
    console.log("[Email] BREVO_API_KEY missing, skipping:", to);
    return false;
  }
  if (!to) return false;

  try {
    const resp = await fetch("https://api.brevo.com/v3/smtp/email", {
      method: "POST",
      headers: {
        "api-key": BREVO_KEY,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        sender: { name: SENDER_NAME, email: SENDER_EMAIL },
        to: [{ email: to }],
        subject,
        htmlContent,
      }),
    });
    if (!resp.ok) {
      const text = await resp.text();
      console.error("[Email] Brevo error:", resp.status, text);
      return false;
    }
    return true;
  } catch (err) {
    console.error("[Email] Send failed:", err.message);
    return false;
  }
}

function wrap(title, body) {
  return `<div style="background:#0f1419;color:#eef2f6;padding:32px;font-family:Georgia,'Times New Roman',serif;max-width:620px;margin:0 auto">
    <p style="text-align:center;color:#c9a87c;font-size:13px;letter-spacing:3px;text-transform:uppercase;margin:0 0 8px">Harbor Song Collective</p>
    <h1 style="font-size:22px;font-weight:600;margin:0 0 20px;color:#eef2f6">${title}</h1>
    <div style="color:#b8c4d0;font-size:15px;line-height:1.7;font-family:Arial,sans-serif">${body}</div>
    <p style="margin-top:28px;font-size:12px;color:#5c6b7a;text-align:center;font-family:Arial,sans-serif">Independent song studio</p>
  </div>`;
}

function tierLabel(tier, extraLanguage) {
  if (tier === "hit") return "Studio Production ($100)";
  return extraLanguage === "yes" ? "Moment Song — one song in another language ($30)" : "Moment Song — one song ($25)";
}

function merchantOrderEmail({ tier, occasion, recipient, notes, customerEmail, amountCents, sessionId, language, extraLanguage }) {
  const amount = (amountCents / 100).toFixed(2);
  const langLine = extraLanguage === "yes" && language
    ? `<p><strong>Language:</strong> ${escapeHtml(language)} — one song in this language ($30)</p>`
    : `<p><strong>Language:</strong> English / default ($25)</p>`;
  return wrap(
    "New song order",
    `<p><strong>Tier:</strong> ${tierLabel(tier, extraLanguage)}</p>
     ${langLine}
     <p><strong>Occasion:</strong> ${escapeHtml(occasion || "")}</p>
     <p><strong>For:</strong> ${escapeHtml(recipient || "")}</p>
     <p><strong>Story &amp; details:</strong></p>
     <p style="background:#161d26;border:1px solid #2a3544;border-radius:8px;padding:14px;white-space:pre-wrap">${escapeHtml(notes || "(none)")}</p>
     <p><strong>Customer email:</strong> ${escapeHtml(customerEmail || "")}</p>
     <p><strong>Amount paid:</strong> $${amount}</p>
     <p style="font-size:12px;color:#8b9aab">Stripe session: ${escapeHtml(sessionId || "")}</p>
     <p style="margin-top:18px"><strong>Deliver within 24–48 hours.</strong></p>`
  );
}

function customerConfirmationEmail({ recipient, tier }) {
  const shareUrl = "https://harbor-song-collective.netlify.app";
  return wrap(
    "Your song is in the queue",
    `<p>Payment received — thank you.</p>
     <p>Our studio is on your brief${recipient ? ` for <strong>${escapeHtml(recipient)}</strong>` : ""}.</p>
     <p>You ordered: <strong>${tierLabel(tier)}</strong></p>
     <p>We write, record, and deliver the <strong>complete song</strong> — professionally sung and ready to share — within <strong>24–48 hours</strong> to this email.</p>
     <p style="margin-top:18px;padding:14px;background:#161d26;border:1px solid #2a3544;border-radius:8px;font-size:14px">
       <strong>Share at work or with family</strong> (copy &amp; paste):<br><br>
       Coworker or friend birthday coming up? Our team got a custom song from Harbor Song Collective — whole track, professionally sung, from $25. Team chip-in works great for the office.<br>
       <a href="${shareUrl}" style="color:#7ee787">${shareUrl}</a>
     </p>
     <p style="font-size:13px;color:#8b9aab;margin-top:16px"><strong>All sales final.</strong> Custom songs are not refundable.</p>
     <p>Questions? Reply to this message.</p>`
  );
}

function escapeHtml(value) {
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

module.exports = {
  sendEmail,
  merchantOrderEmail,
  customerConfirmationEmail,
};
