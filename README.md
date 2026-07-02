# Stripe Flutter Payment Integration

An enterprise-ready Flutter mobile application integrated with Stripe's official SDK using a clean, scalable Clean Architecture pattern. Connects to a secure, modular Node.js Express backend to execute transactions and retrieve payment history safely.

---

## 📸 Screenshots

| Home Checkout Screen | Payment History Screen |
| :---: | :---: |
| ![Home Screen](ss/home.jpg) | ![Payment History Screen](ss/history.jpg) |

---

## 📱 Features

- **Clean Architecture & SOLID Principles**: Clearly decoupled modules separating Presentation (BLoC & UI), Domain (Entities, Repositories, Use Cases), and Data (Models, Data Sources, API Services) layers.
- **Stripe SDK Integration**: Implements the official `flutter_stripe` package for tokenizing card details client-side, ensuring complete PCI-DSS compliance.
- **Secure API Communication**: Generates cryptographically secure `Idempotency-Key` headers on client requests to protect against duplicate billing.
- **Paginated Payment History**: Displays a beautiful transaction history list featuring pull-to-refresh and automatic scroll-based pagination.
- **Interactive 3D Secure (SCA)**: Seamlessly triggers Strong Customer Authentication (SCA) dialogs for cards requiring multi-factor authentication.
- **Visual Design & State Management**: Standardized BLoCs for payment execution and transaction history, styled with premium animations and colored status badges.

---

## 🛠️ Technology Stack

- **Framework**: Flutter (Dart SDK ^3.11.5)
- **State Management**: flutter_bloc (BLoC pattern)
- **Navigation**: go_router
- **HTTP Client**: dio (with logger interceptors)
- **Dependency Injection**: get_it (Service Locator)
- **Security & Helpers**:
  - `flutter_stripe`: Official Stripe bindings
  - `flutter_dotenv`: Environment variables configurations
  - `equatable`: Value-equality comparison

---

## 📋 Prerequisites

Before running the Flutter application, ensure you have:
- Flutter SDK installed and configured on your machine.
- An emulator or physical test device (Android / iOS).
- A Stripe Developer Account to retrieve your Publishable Key (`pk_test_...`).

---

## 🔧 Installation & Setup

1. **Configure Environment Variables**:
   Create a `.env` file at the root of the project:
   ```env
   STRIPE_PUBLISHABLE_KEY=pk_test_...yourPublishableKey
   # Use http://10.0.2.2:3000 for Android emulator, or http://localhost:3000 for iOS simulator
   API_URL=http://10.0.2.2:3000
   ```
2. **Fetch Dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the Application**:
   Ensure your backend API server is running, then execute:
   ```bash
   flutter run
   ```

---

## 💳 Stripe Test Card Credentials

Use these test cards to verify checkout, decline, and pending flows:

| Scenario / Result | Card Number | Expiry Date | CVC | Expected Result |
| :--- | :--- | :--- | :--- | :--- |
| **Successful Payment** | `4242 4242 4242 4242` | Future Date | Any | Payment completes successfully |
| **Authentication (3DS)**| `3184 9999 9999 9999` | Future Date | Any | Enforces 3D Secure validation step |
| **Declined Card** | `4000 0000 0000 0002` | Future Date | Any | General decline message |
| **Insufficient Funds** | `4000 0000 0000 9995` | Future Date | Any | Fails with "insufficient funds" error |
| **Expired Card** | `4000 0000 0000 0069` | Past Date | Any | Fails with "expired card" error |
| **Incorrect CVC** | `4000 0000 0000 0101` | Future Date | Wrong | Fails with incorrect CVC error |

---

## 🗺️ Future Requirements & Roadmap

- [ ] **Biometrics Authentication**: Request face/fingerprint validation before proceeding to the checkout sheet.
- [ ] **Offline Cache**: Store payment history locally using Hive or SQLite to allow offline record viewing.
- [ ] **SSL Pinning Enforcement**: Integrate `http_certificate_pinning` in `ApiClient` to protect requests from proxy inspections.
- [ ] **Receipt Downloads**: Add PDF export capabilities to transaction details.
