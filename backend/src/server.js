const express = require('express');
const cors = require('cors');
const { securityHeaders, rateLimiter } = require('./middleware/security');
const paymentRoutes = require('./routes/payment.routes');
const errorHandler = require('./middleware/error');
const { port } = require('./config/stripe');

const app = express();

// 1. Enforce security headers with Helmet
app.use(securityHeaders);

// 2. Enable Cross-Origin Resource Sharing (CORS) for API consumers
app.use(cors({
  origin: '*', // Customize this in production to match your allowed origins
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key', 'stripe-signature'],
}));

// 3. Apply global API rate limiting to mitigate abuse
app.use(rateLimiter);

// 4. Mount Stripe & payment routes
// NOTE: Body parsing is managed on a per-route basis inside the payment router
app.use('/', paymentRoutes);

// 5. Centralized Error Handler Middleware (Must be registered last)
app.use(errorHandler);

// Start the Express HTTP server
app.listen(port, '0.0.0.0', () => {
  console.log(`[Enterprise Server] Listening on port ${port} (binding to 0.0.0.0)`);
});
