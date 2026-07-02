const express = require('express');
const { createPaymentIntent, handleWebhook } = require('../controllers/payment.controller');
const { getPaymentHistory } = require('../controllers/payment.history.controller');
const { validatePaymentIntentRequest } = require('../middleware/validation');

const router = express.Router();

/**
 * Stripe Webhook Route
 * NOTE: The raw body must be preserved for signature verification.
 * We apply express.raw parser specifically to this route.
 */
router.post(
  '/webhook',
  express.raw({ type: 'application/json' }),
  handleWebhook
);

/**
 * Create PaymentIntent Route
 * Parses JSON request bodies, runs validation middleware, and handles logic.
 */
router.post(
  '/create-payment-intent',
  express.json(),
  validatePaymentIntentRequest,
  createPaymentIntent
);

/**
 * Get Payment History Route
 * Retrieves payments list with cursor-based pagination.
 */
router.get(
  '/payment-history',
  getPaymentHistory
);

module.exports = router;
