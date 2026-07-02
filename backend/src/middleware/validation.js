/**
 * Input validation middleware for payment endpoints.
 */

const validatePaymentIntentRequest = (req, res, next) => {
  const { amount, currency } = req.body;
  const idempotencyKey = req.headers['idempotency-key'];

  // 1. Enforce Idempotency Key
  if (!idempotencyKey) {
    return res.status(400).json({
      error: 'Idempotency-Key header is required for creating a PaymentIntent to prevent duplicate charges.'
    });
  }

  if (typeof idempotencyKey !== 'string' || idempotencyKey.trim().length < 10) {
    return res.status(400).json({
      error: 'Invalid Idempotency-Key header format. Provide a unique identifier (e.g., UUID).'
    });
  }

  // 2. Validate Amount
  if (amount === undefined || amount === null) {
    return res.status(400).json({ error: 'Amount is required.' });
  }

  const parsedAmount = parseInt(amount, 10);
  if (isNaN(parsedAmount) || parsedAmount !== Number(amount) || parsedAmount <= 0) {
    return res.status(400).json({
      error: 'Invalid amount. Must be a positive integer representing cents (smallest currency unit).'
    });
  }

  // Minimum amount validation (Stripe minimum is usually 50 cents)
  if (parsedAmount < 50) {
    return res.status(400).json({
      error: 'Amount must be at least 50 cents (or equivalent minimum amount for Stripe).'
    });
  }

  // 3. Validate Currency
  if (!currency || typeof currency !== 'string') {
    return res.status(400).json({ error: 'Currency is required.' });
  }

  const cleanCurrency = currency.trim().toLowerCase();
  if (cleanCurrency.length !== 3) {
    return res.status(400).json({
      error: 'Invalid currency format. Must be a 3-character ISO currency code (e.g., "usd").'
    });
  }

  // Update parsed/cleaned fields back to request body/locals
  req.validatedBody = {
    amount: parsedAmount,
    currency: cleanCurrency,
    idempotencyKey: idempotencyKey.trim()
  };

  next();
};

module.exports = {
  validatePaymentIntentRequest,
};
