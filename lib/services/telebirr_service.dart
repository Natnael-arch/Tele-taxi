import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import '../models/payment.dart';
import '../config/telebirr_config.dart';

class TelebirrService {
  // Generate unique transaction ID
  String _generateTransactionId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'TX_${timestamp}_${random.nextInt(9999)}';
  }
  
  // Generate signature for Telebirr API
  String _generateSignature(Map<String, dynamic> data) {
    final sortedKeys = data.keys.toList()..sort();
    final queryString = sortedKeys.map((key) => '$key=${data[key]}').join('&');
    final signature = Hmac(sha256, utf8.encode(TelebirrConfig.secretKey))
        .convert(utf8.encode(queryString))
        .toString();
    return signature;
  }
  
  // Generate merchant QR code for platform account
  Future<Map<String, dynamic>> generateMerchantQRCode({
    required String driverId,
    required String sessionId,
    required double amount,
    required String customerName,
  }) async {
    if (TelebirrConfig.isDevelopmentMode) {
      return await generateMockMerchantQRCode(
        driverId: driverId,
        sessionId: sessionId,
        amount: amount,
        customerName: customerName,
      );
    }

    try {
      final transactionId = _generateTransactionId();
      
      // Platform generates QR code pointing to platform account with driver metadata
      final requestData = {
        'apiKey': TelebirrConfig.apiKey,
        'merchantId': TelebirrConfig.platformMerchantId,
        'transactionId': transactionId,
        'amount': amount.toString(),
        'currency': 'ETB',
        'description': 'Taxi payment for $customerName - Driver: $driverId',
        'driverId': driverId,
        'sessionId': sessionId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      final signature = _generateSignature(requestData);
      requestData['signature'] = signature;
      
      final response = await http.post(
        Uri.parse('${TelebirrConfig.baseUrl}${TelebirrConfig.merchantQrGenerationEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${TelebirrConfig.apiKey}',
        },
        body: jsonEncode(requestData),
      );
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'transactionId': transactionId,
          'qrCodeData': responseData['qrCodeData'] ?? '',
          'paymentUrl': responseData['paymentUrl'] ?? '',
          'amount': amount,
          'driverId': driverId,
          'sessionId': sessionId,
        };
      } else {
        throw Exception('Failed to generate merchant QR code: ${response.statusCode}');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Transfer net amount to driver after platform receives payment
  Future<Map<String, dynamic>> transferToDriver({
    required String driverPhoneNumber,
    required double netAmount,
    required String transactionId,
    required String driverId,
  }) async {
    if (TelebirrConfig.isDevelopmentMode) {
      return await transferMockToDriver(
        driverPhoneNumber: driverPhoneNumber,
        netAmount: netAmount,
        transactionId: transactionId,
        driverId: driverId,
      );
    }

    try {
      final requestData = {
        'apiKey': TelebirrConfig.apiKey,
        'transactionId': 'TR_${transactionId}',
        'amount': netAmount.toString(),
        'currency': 'ETB',
        'recipientPhoneNumber': driverPhoneNumber,
        'description': 'Net payment for driver $driverId - Transaction: $transactionId',
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      final signature = _generateSignature(requestData);
      requestData['signature'] = signature;
      
      final response = await http.post(
        Uri.parse('${TelebirrConfig.baseUrl}${TelebirrConfig.transferToDriverEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${TelebirrConfig.apiKey}',
        },
        body: jsonEncode(requestData),
      );
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'transferTransactionId': 'TR_${transactionId}',
          'amount': netAmount,
          'status': 'transferred',
          'driverId': driverId,
        };
      } else {
        throw Exception('Failed to transfer to driver: ${response.statusCode}');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Check payment status (platform receives payment)
  Future<Map<String, dynamic>> checkPaymentStatus(String transactionId) async {
    if (TelebirrConfig.isDevelopmentMode) {
      return await checkMockPaymentStatus(transactionId);
    }

    try {
      final requestData = {
        'apiKey': TelebirrConfig.apiKey,
        'transactionId': transactionId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      final signature = _generateSignature(requestData);
      requestData['signature'] = signature;
      
      final response = await http.get(
        Uri.parse('${TelebirrConfig.baseUrl}${TelebirrConfig.paymentStatusEndpoint}/$transactionId'),
        headers: {
          'Authorization': 'Bearer ${TelebirrConfig.apiKey}',
          'X-Signature': signature,
        },
      );
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'status': responseData['status'] ?? 'pending',
          'amount': responseData['amount'] ?? 0.0,
          'customerName': responseData['customerName'] ?? '',
          'timestamp': responseData['timestamp'] ?? '',
          'driverId': responseData['driverId'] ?? '',
        };
      } else {
        throw Exception('Failed to check payment status: ${response.statusCode}');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Mock implementation for development/testing
  Future<Map<String, dynamic>> generateMockMerchantQRCode({
    required String driverId,
    required String sessionId,
    required double amount,
    required String customerName,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));
    
    final transactionId = _generateTransactionId();
    
    // Generate mock QR code data pointing to platform account with driver metadata
    final qrCodeData = {
      'merchantId': TelebirrConfig.platformMerchantId,
      'transactionId': transactionId,
      'amount': amount,
      'platformPhoneNumber': TelebirrConfig.platformPhoneNumber,
      'driverId': driverId,
      'sessionId': sessionId,
      'description': 'Taxi payment for $customerName - Driver: $driverId',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    return {
      'success': true,
      'transactionId': transactionId,
      'qrCodeData': jsonEncode(qrCodeData),
      'paymentUrl': 'telebirr://pay?merchant=${TelebirrConfig.platformMerchantId}&transaction=$transactionId&amount=$amount&driver=$driverId',
      'amount': amount,
      'driverId': driverId,
      'sessionId': sessionId,
    };
  }
  
  // Mock transfer to driver
  Future<Map<String, dynamic>> transferMockToDriver({
    required String driverPhoneNumber,
    required double netAmount,
    required String transactionId,
    required String driverId,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate random transfer success
    final random = Random();
    final isSuccessful = random.nextBool();
    
    if (isSuccessful) {
      return {
        'success': true,
        'transferTransactionId': 'TR_${transactionId}',
        'amount': netAmount,
        'status': 'transferred',
        'driverId': driverId,
      };
    } else {
      return {
        'success': false,
        'error': 'Transfer to driver failed',
      };
    }
  }
  
  // Mock payment status check
  Future<Map<String, dynamic>> checkMockPaymentStatus(String transactionId) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate random payment completion
    final random = Random();
    final isCompleted = random.nextBool();
    
    if (isCompleted) {
      return {
        'success': true,
        'status': 'completed',
        'amount': TelebirrConfig.minPaymentAmount + random.nextDouble() * (TelebirrConfig.maxPaymentAmount - TelebirrConfig.minPaymentAmount),
        'customerName': _getRandomCustomerName(),
        'timestamp': DateTime.now().toIso8601String(),
        'driverId': 'DRIVER_${random.nextInt(999)}',
      };
    } else {
      return {
        'success': true,
        'status': 'pending',
        'amount': 0.0,
        'customerName': '',
        'timestamp': '',
        'driverId': '',
      };
    }
  }
  
  // Get random Ethiopian customer name
  String _getRandomCustomerName() {
    final names = [
      'Abebe Kebede',
      'Tigist Haile',
      'Yohannes Tesfaye',
      'Rahel Assefa',
      'Dawit Mengistu',
      'Sara Tadesse',
      'Mekonnen Alemu',
      'Bethel Solomon',
      'Daniel Girma',
      'Hanna Demeke',
    ];
    return names[Random().nextInt(names.length)];
  }
  
  // Calculate service fee
  double calculateServiceFee(double amount) {
    return amount * TelebirrConfig.serviceFeePercentage;
  }
  
  // Get net amount transferred to driver
  double getNetAmount(double amount) {
    return amount - calculateServiceFee(amount);
  }
} 