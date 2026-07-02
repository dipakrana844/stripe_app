const Stripe = require('stripe');
const dotenv = require('dotenv');

dotenv.config();

const stripeSecretKey = process.env.STRIPE_SECRET_KEY;
const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;

if (!stripeSecretKey) {
  console.error("FATAL ERROR: STRIPE_SECRET_KEY is not defined in environment variables.");
  process.exit(1);
}

if (!webhookSecret) {
  console.warn("WARNING: STRIPE_WEBHOOK_SECRET is not defined. Webhook signature verification will fail unless configured.");
}

const stripe = new Stripe(stripeSecretKey, {
  apiVersion: '2023-10-16', // Pinning to a stable Stripe API version
});

module.exports = {
  stripe,
  webhookSecret,
  port: process.env.PORT || 3000,
};
