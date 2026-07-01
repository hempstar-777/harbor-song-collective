const Stripe = require("stripe");

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "Content-Type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

exports.handler = async (event) => {
  if (event.httpMethod === "OPTIONS") {
    return { statusCode: 204, headers: cors, body: "" };
  }
  if (event.httpMethod !== "POST") {
    return {
      statusCode: 405,
      headers: cors,
      body: JSON.stringify({ error: "Method not allowed" }),
    };
  }

  const secret = process.env.STRIPE_SECRET_KEY;
  if (!secret) {
    return {
      statusCode: 500,
      headers: cors,
      body: JSON.stringify({ error: "Stripe is not configured on the server." }),
    };
  }

  let body;
  try {
    body = JSON.parse(event.body || "{}");
  } catch {
    return {
      statusCode: 400,
      headers: cors,
      body: JSON.stringify({ error: "Invalid JSON body." }),
    };
  }

  const { tier, occasion, recipient, notes, email } = body;
  if (!occasion || !recipient || !email) {
    return {
      statusCode: 400,
      headers: cors,
      body: JSON.stringify({ error: "Missing required fields." }),
    };
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return {
      statusCode: 400,
      headers: cors,
      body: JSON.stringify({ error: "Invalid email address." }),
    };
  }

  const isHit = tier === "hit";
  const amount = isHit ? 10000 : 2500;
  const productName = isHit ? "Studio Production" : "Moment Song";

  const host =
    event.headers.origin ||
    (event.headers.referer || "").replace(/\/$/, "") ||
    process.env.URL ||
    process.env.DEPLOY_URL ||
    "https://harborsongcollective.netlify.app";

  const stripe = new Stripe(secret);

  try {
    const session = await stripe.checkout.sessions.create({
      mode: "payment",
      customer_email: email,
      line_items: [
        {
          price_data: {
            currency: "usd",
            unit_amount: amount,
            product_data: {
              name: `Harbor Song Collective — ${productName}`,
              description: `${occasion} for ${recipient}`.slice(0, 500),
            },
          },
          quantity: 1,
        },
      ],
      metadata: {
        tier: tier || "event",
        occasion: String(occasion).slice(0, 200),
        recipient: String(recipient).slice(0, 200),
        notes: String(notes || "").slice(0, 500),
        merchant: process.env.MERCHANT_EMAIL || "hempstar777@yahoo.ca",
      },
      success_url: `${host}/?success=1`,
      cancel_url: `${host}/`,
    });

    return {
      statusCode: 200,
      headers: { ...cors, "Content-Type": "application/json" },
      body: JSON.stringify({ url: session.url }),
    };
  } catch (err) {
    return {
      statusCode: 500,
      headers: cors,
      body: JSON.stringify({ error: err.message || "Checkout failed." }),
    };
  }
};
