const { stripe, webhookSecret } = require('../config/stripe');

/**
 * Controller handling payment-related operations.
 */

/**
 * Creates a Stripe PaymentIntent with SCA (3D Secure) and idempotency verification.
 */
const createPaymentIntent = async (req, res, next) => {
  try {
    const { amount, currency, idempotencyKey } = req.validatedBody;

    console.log(`[PaymentController] Creating PaymentIntent. Amount: ${amount}, Currency: ${currency}`);

    // Create the PaymentIntent using the Stripe SDK
    const paymentIntent = await stripe.paymentIntents.create(
      {
        amount,
        currency,
        payment_method_types: ['card'],
        // Enforce 3D Secure (SCA) authentication on card payments
        payment_method_options: {
          card: {
            request_three_d_secure: 'any', // Force 3D Secure challenge if supported
          },
        },
        metadata: {
          integration: 'flutter_clean_architecture',
          environment: process.env.NODE_ENV || 'development',
        },
      },
      {
        // Pass the idempotency key to prevent double charging on duplicate client retries
        idempotencyKey,
      }
    );

    res.status(200).json({
      clientSecret: paymentIntent.client_secret,
      id: paymentIntent.id,
      status: paymentIntent.status,
    });
  } catch (error) {
    next(error);
  }
};

/**
 * Processes incoming Stripe webhooks after signature validation.
 */
const handleWebhook = async (req, res, next) => {
  const sig = req.headers['stripe-signature'];
  let event;

  // Ensure webhook secret is set before attempting verification
  if (!webhookSecret) {
    console.error('[Webhook Error] Webhook secret is not configured. Cannot verify webhook signature.');
    return res.status(500).json({ error: 'Webhook secret is not configured on the server.' });
  }

  try {
    // Validate signature and construct the Stripe event
    // Note: req.body MUST be the raw buffer to verify the signature properly
    event = stripe.webhooks.constructEvent(req.body, sig, webhookSecret);
  } catch (err) {
    console.error(`[Webhook Error] Signature verification failed: ${err.message}`);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle the verified event type
  console.log(`[Webhook Success] Verified event received: ${event.id} of type ${event.type}`);

  try {
    switch (event.type) {
      case 'payment_intent.succeeded': {
        const paymentIntent = event.data.object;
        console.log(`[Stripe Webhook] PaymentIntent ${paymentIntent.id} succeeded for amount ${paymentIntent.amount}`);
        // TODO: Update database status here to 'Paid'
        break;
      }
      case 'payment_intent.payment_failed': {
        const paymentIntent = event.data.object;
        const errorMessage = paymentIntent.last_payment_error
          ? paymentIntent.last_payment_error.message
          : 'Unknown payment error';
        console.log(`[Stripe Webhook] PaymentIntent ${paymentIntent.id} failed: ${errorMessage}`);
        // TODO: Update database status here to 'Failed'
        break;
      }
      case 'payment_intent.created': {
        const paymentIntent = event.data.object;
        console.log(`[Stripe Webhook] PaymentIntent ${paymentIntent.id} was created.`);
        break;
      }
      default:
        console.log(`[Stripe Webhook] Unhandled event type: ${event.type}`);
    }

    // Return a 200 response to acknowledge receipt of the event
    res.status(200).json({ received: true });
  } catch (error) {
    console.error('[Stripe Webhook] Error processing event data:', error);
    next(error);
  }
};

module.exports = {
  createPaymentIntent,
  handleWebhook,
};
