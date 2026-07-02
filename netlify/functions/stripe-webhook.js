const Stripe = require("stripe");
const {
  sendEmail,
  merchantOrderEmail,
  customerConfirmationEmail,
} = require("./lib/email");

exports.handler = async (event) => {
  if (event.httpMethod !== "POST") {
    return { statusCode: 405, body: "Method not allowed" };
  }

  const secret = process.env.STRIPE_SECRET_KEY;
  const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;
  if (!secret || !webhookSecret) {
    console.error("[Webhook] Missing STRIPE_SECRET_KEY or STRIPE_WEBHOOK_SECRET");
    return { statusCode: 500, body: "Webhook not configured" };
  }

  const stripe = new Stripe(secret);
  const signature = event.headers["stripe-signature"];
  let rawBody = event.body;
  if (event.isBase64Encoded) {
    rawBody = Buffer.from(event.body, "base64").toString("utf8");
  }

  let stripeEvent;
  try {
    stripeEvent = stripe.webhooks.constructEvent(rawBody, signature, webhookSecret);
  } catch (err) {
    console.error("[Webhook] Signature error:", err.message);
    return { statusCode: 400, body: `Webhook Error: ${err.message}` };
  }

  if (stripeEvent.type === "checkout.session.completed") {
    const session = stripeEvent.data.object;
    const meta = session.metadata || {};

    if (meta.type !== "custom_song") {
      return { statusCode: 200, body: JSON.stringify({ received: true, skipped: true }) };
    }

    const customerEmail = session.customer_details?.email || session.customer_email || "";
    const amount =
      session.amount_total || session.amount_subtotal || 0;
    const merchant = process.env.MERCHANT_EMAIL || meta.merchant || "";

    const orderHtml = merchantOrderEmail({
      tier: meta.tier || "event",
      occasion: meta.occasion,
      recipient: meta.recipient,
      notes: meta.notes,
      customerEmail,
      amountCents: amount,
      sessionId: session.id,
      language: meta.language,
      extraLanguage: meta.extra_language,
    });

    if (merchant) {
      await sendEmail(
        merchant,
        `New song order — ${meta.recipient || "customer"}`,
        orderHtml
      );
    }

    if (customerEmail) {
      await sendEmail(
        customerEmail,
        "Your custom song order is confirmed",
        customerConfirmationEmail({
          recipient: meta.recipient,
          tier: meta.tier || "event",
        })
      );
    }

    console.log("[Webhook] Order processed:", meta.recipient, "->", merchant);
  }

  return { statusCode: 200, body: JSON.stringify({ received: true }) };
};
