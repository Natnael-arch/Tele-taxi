class TelebirrConfig {
  // Platform Telebirr Account (MVP Mock Data)
  static const String platformPhoneNumber = '0912345678'; // Platform's Telebirr account
  static const String platformMerchantId = 'PLATFORM_001'; // Platform merchant ID
  
  // Telebirr API Configuration (Mock for MVP)
  static const String baseUrl = 'https://telebirr.et'; // Replace with actual Telebirr API URL
  static const String apiKey = 'YOUR_TELEBIRR_API_KEY'; // Replace with your API key
  static const String secretKey = 'YOUR_TELEBIRR_SECRET_KEY'; // Replace with your secret key
  
  // Service fee percentage (e.g., 5% = 0.05)
  static const double serviceFeePercentage = 0.05; // 5% service fee
  
  // Payment timeout in minutes
  static const int paymentTimeoutMinutes = 5;
  
  // Payment status check interval in seconds
  static const int statusCheckIntervalSeconds = 10;
  
  // Mock payment generation interval in seconds
  static const int mockPaymentIntervalSeconds = 30;
  
  // Minimum and maximum payment amounts for mock data
  static const double minPaymentAmount = 15.0;
  static const double maxPaymentAmount = 50.0;
  
  // Development mode (use mock data instead of real API)
  static const bool isDevelopmentMode = true;
  
  // Payment flow type - Platform as Intermediary
  static const String paymentFlowType = 'platform_intermediary';
  
  // API endpoints (Mock for MVP)
  static const String merchantQrGenerationEndpoint = '/api/merchant/qr/generate';
  static const String paymentStatusEndpoint = '/api/payment/status';
  static const String transferToDriverEndpoint = '/api/transfer/to-driver';
  static const String webhookEndpoint = '/api/webhook/payment-received';
  
  // Error messages
  static const String networkError = 'Network error occurred. Please check your connection.';
  static const String apiError = 'API error occurred. Please try again.';
  static const String timeoutError = 'Payment timeout. Please try again.';
  static const String invalidResponseError = 'Invalid response from server.';
  static const String transferError = 'Transfer to driver failed. Please try again.';
  static const String qrGenerationError = 'QR code generation failed. Please try again.';
} 