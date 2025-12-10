# TeleTaxi

A Flutter app for taxi drivers to manage payments and trips with **Telebirr** integration.

## 🚕 Business Model

This app enables taxi drivers to:
- **Accept payments** via Telebirr (Ethiopia's mobile money service)
- **Track payments** in real-time with transaction details
- **Receive service fees** automatically deducted from each payment
- **Monitor earnings** with detailed payment history

**Revenue Model**: 5% service fee deducted from each payment to the platform.

## ✨ Features

- **Driver Authentication**: Simple login with name and phone number
- **Telebirr QR Code**: Display QR code for customers to scan and pay
- **Real-time Payment Tracking**: Monitor payment status (pending, completed, failed)
- **Service Fee Management**: Automatic calculation and display of platform fees
- **Trip Management**: Start and end trips with payment tracking
- **Payment History**: View past trips and earnings with detailed breakdown
- **Clean UI**: Modern, mobile-optimized interface

## 🏗️ Project Structure

```
lib/
├── models/
│   ├── driver.dart
│   ├── payment.dart (updated with Telebirr fields)
│   └── session.dart
├── screens/
│   ├── login_screen.dart
│   ├── dashboard_screen.dart (updated with Telebirr UI)
│   └── history_screen.dart
├── widgets/
│   └── payment_card.dart (updated with payment status)
├── services/
│   ├── mock_api_service.dart (updated with Telebirr integration)
│   └── telebirr_service.dart (NEW - Telebirr API integration)
├── providers/
│   └── app_provider.dart (updated with payment status checking)
└── main.dart
```

## 🚀 Setup Instructions

1. **Install Flutter**: Make sure you have Flutter installed on your system
   ```bash
   flutter doctor
   ```

2. **Install Dependencies**: Run the following command to install all required packages
   ```bash
   flutter pub get
   ```

3. **Configure Telebirr API**: Update the API credentials in `lib/services/telebirr_service.dart`
   ```dart
   static const String _apiKey = 'YOUR_TELEBIRR_API_KEY';
   static const String _secretKey = 'YOUR_TELEBIRR_SECRET_KEY';
   ```

4. **Run the App**: Start the development server
   ```bash
   flutter run
   ```

## 📦 Dependencies

- `provider`: State management
- `qr_flutter`: QR code generation
- `http`: HTTP requests for Telebirr API
- `crypto`: Cryptographic functions for API signatures
- `shared_preferences`: Local data storage
- `flutter`: Core Flutter framework

## 💰 How It Works

### For Drivers:
1. **Login**: Enter your name and phone number (used as Telebirr wallet)
2. **Start Trip**: Begin a session to start accepting payments
3. **Display QR Code**: Customers scan your phone number QR code
4. **Monitor Payments**: Real-time updates of payment status
5. **Track Earnings**: See total earnings and service fees deducted
6. **End Trip**: Conclude session and view final earnings

### For Customers:
1. **Scan QR Code**: Use Telebirr app to scan driver's QR code
2. **Enter Amount**: Input the fare amount
3. **Confirm Payment**: Complete payment via Telebirr
4. **Driver Notified**: Driver sees payment status update in real-time

## 🔧 Telebirr Integration

### API Endpoints (Mock Implementation):
- `POST /api/payment/request`: Create payment request
- `GET /api/payment/status/{transactionId}`: Check payment status

### Payment Flow:
1. **Create Payment Request**: Generate QR code and transaction ID
2. **Customer Payment**: Customer pays via Telebirr app
3. **Status Checking**: App polls for payment status every 10 seconds
4. **Fee Deduction**: 5% service fee automatically calculated
5. **Driver Receives**: Net amount (total - service fee) to driver's Telebirr account

## 📊 Payment Details

- **Service Fee**: 5% of each payment
- **Payment Status**: pending → completed/failed
- **Transaction Tracking**: Unique transaction IDs for each payment
- **Real-time Updates**: Payment status checked every 10 seconds
- **Timeout Handling**: Payments marked as failed after 5 minutes

## 🎯 Mock Data

- **Driver Phone**: Used as Telebirr wallet address
- **Customer Names**: Ethiopian names for realistic simulation
- **Payment Amounts**: Random amounts between 15-50 ETB
- **Payment Frequency**: Every 30 seconds during active trips
- **Service Fee**: 5% of payment amount

## 🔄 State Management

The app uses Provider for state management with:
- `AppProvider`: Main state provider handling authentication, sessions, and payments
- `TelebirrService`: Handles Telebirr API integration and payment processing
- `MockApiService`: Simulates backend operations with Telebirr integration

## 🚀 Future Enhancements

- Real Telebirr API integration
- Push notifications for payments
- Offline support
- Payment analytics and reports
- Driver profile management
- Real-time GPS tracking
- Customer rating system
- Multiple payment methods support 