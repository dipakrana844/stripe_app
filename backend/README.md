# Stripe Payment Integration Backend API

An enterprise-ready Node.js & Express backend API configured for secure payment processing with Stripe. Designed with clean modular architecture, strict security standards, and comprehensive logging.

---

## 🚀 Features

- **Enterprise Security**: Integrates `helmet` for secure HTTP headers and `express-rate-limit` to prevent denial-of-service (DoS) attacks.
- **Idempotent Payment Intents**: Enforces mandatory `Idempotency-Key` headers on state-changing API operations to prevent double-billing.
- **Secure Webhooks**: Implements strict cryptographic signature verification on Stripe webhook endpoints to validate events.
- **Robust Validation**: Custom request middleware filters, validates, and cleans parameters (`amount`, `currency`) before interacting with payment gateways.
- **Clean Error Architecture**: Maps Stripe-specific failures (card declines, rate limits) into clear, standardized error responses without exposing internal server stacks in production.
- **Modular Directory Organization**: Scalable structure separating routes, controllers, configuration, and middleware under a dedicated `src/` folder.

---

## 🛠️ Technology Stack

- **Runtime**: Node.js (v18+)
- **Framework**: Express.js
- **Payment SDK**: Stripe Node.js SDK
- **Security & Utilities**:
  - `helmet`: Header protection
  - `express-rate-limit`: Rate limiter middleware
  - `dotenv`: Environment configuration
  - `cors`: Cross-Origin Resource Sharing control

---

## 📋 Prerequisites

Before running the API server, ensure you have:
- Node.js installed (v18 or higher recommended)
- A Stripe Developer Account to retrieve test keys

---

## 🔧 Installation & Setup

1. **Navigate to the Backend Directory**:
   ```bash
   cd backend
   ```
2. **Install Package Dependencies**:
   ```bash
   npm install
   ```
3. **Configure Environment Variables**:
   Create a `.env` file in the `backend/` root directory and set the following parameters:
   ```env
   STRIPE_SECRET_KEY=sk_test_...yourSecretKey
   STRIPE_WEBHOOK_SECRET=whsec_...yourWebhookSecret (Optional for local testing, mandatory for production)
   PORT=3000
   ```

---

## 🚀 Running the Server

- **Development Mode** (auto-reloads on changes):
  ```bash
   npm run dev
   ```
- **Production Mode**:
  ```bash
   npm start
   ```

---

## 📡 API Contract Guidelines

### 1. Create PaymentIntent
- **Endpoint**: `POST /create-payment-intent`
- **Headers**:
  - `Content-Type: application/json`
  - `Idempotency-Key: <unique_uuid_or_string>` (Mandatory)
- **Request Body**:
  ```json
  {
    "amount": 5000,
    "currency": "usd"
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "clientSecret": "pi_3TolD7FadIbul..._secret_...",
    "id": "pi_3TolD7FadIbul...",
    "status": "requires_payment_method"
  }
  ```

### 2. Get Payment History
- **Endpoint**: `GET /payment-history`
- **Query Parameters**:
  - `limit`: `number` (optional, default: 10)
  - `starting_after`: `string` (optional, Stripe PaymentIntent ID for pagination)
- **Response (200 OK)**:
  ```json
  {
    "object": "list",
    "data": [
      {
        "id": "pi_3Tol...",
        "amount": 5000,
        "currency": "usd",
        "status": "succeeded",
        "created": 1782977481,
        "cardBrand": "visa",
        "cardLast4": "4242",
        "description": "Payment transaction"
      }
    ],
    "hasMore": false
  }
  ```

### 3. Stripe Webhook Listener
- **Endpoint**: `POST /webhook`
- **Headers**:
  - `stripe-signature`: `<signature_from_stripe>`
- **Expected Payload**: Raw JSON binary from Stripe webhooks.

---

## 🗺️ Future Requirements & Roadmap

- [ ] **Multi-Payment Method Support**: Integrate local debit options, ACH transfers, Google Pay, and Apple Pay.
- [ ] **Database Integration**: Set up MongoDB or PostgreSQL to persist client transaction logs locally.
- [ ] **Auth Gateway**: Implement JWT-based API gatekeepers to ensure only authenticated users can check out.
- [ ] **Metrics Dashboard**: Set up Prometheus/Grafana logging for tracking API latencies and transaction success rates.
