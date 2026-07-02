class AppConstants {
  static const String appName = 'Stripe Payment Integration';
  
  // Default network configuration
  static const int connectTimeout = 15000; // 15s
  static const int receiveTimeout = 15000; // 15s
  
  // API endpoints
  static const String createPaymentIntentEndpoint = '/create-payment-intent';
  static const String paymentHistoryEndpoint = '/payment-history';
  
  // Supported currencies list
  static const List<String> supportedCurrencies = ['USD', 'EUR', 'GBP', 'CAD', 'INR', 'AUD'];
}
