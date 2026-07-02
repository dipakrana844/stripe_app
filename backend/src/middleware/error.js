/**
 * Centralized error handler middleware for Express.
 */

const errorHandler = (err, req, res, next) => {
  console.error('[Error Handler] Caught error:', err);

  // Stripe specific error handling
  if (err.type) {
    switch (err.type) {
      case 'StripeCardError':
        // A declined card error
        return res.status(402).json({ error: err.message });
      case 'StripeRateLimitError':
        // Too many requests made to the API too quickly
        return res.status(429).json({ error: 'Too many requests. Please try again later.' });
      case 'StripeInvalidRequestError':
        // Invalid parameters were passed to Stripe's API
        return res.status(400).json({ error: err.message });
      case 'StripeAPIError':
        // An error occurred internally with Stripe's servers
        return res.status(502).json({ error: 'Stripe API encountered an issue. Please try again.' });
      case 'StripeConnectionError':
        // Some sort of error occurred during the HTTPS communication
        return res.status(502).json({ error: 'Failed to connect to the payment gateway.' });
      case 'StripeAuthenticationError':
        // You probably used an incorrect API key
        console.error('[Stripe Config Error] Authentication with Stripe failed.');
        return res.status(500).json({ error: 'Payment service authentication issue.' });
      default:
        break;
    }
  }

  // Generic fallback error
  const statusCode = err.status || 500;
  const response = {
    error: err.message || 'An internal server error occurred.'
  };

  // Only attach stack trace in non-production environments
  if (process.env.NODE_ENV !== 'production' && err.stack) {
    response.stack = err.stack;
  }

  res.status(statusCode).json(response);
};

module.exports = errorHandler;
