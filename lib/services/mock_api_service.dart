import 'dart:async';
import 'dart:math';
import '../models/driver.dart';
import '../models/payment.dart';
import '../models/session.dart';
import '../services/telebirr_service.dart';
import '../config/telebirr_config.dart';

class MockApiService {
  static final MockApiService _instance = MockApiService._internal();
  factory MockApiService() => _instance;
  MockApiService._internal();

  // Mock data
  Driver? _currentDriver;
  Session? _currentSession;
  final List<Session> _sessions = [];
  Timer? _paymentTimer;
  final Random _random = Random();
  final TelebirrService _telebirrService = TelebirrService();

  // Pending payment requests (platform receives payment)
  final Map<String, Map<String, dynamic>> _pendingPayments = {};
  
  // Pending transfers to drivers
  final Map<String, Map<String, dynamic>> _pendingTransfers = {};

  // Driver operations
  Future<Driver> login(String name, String phoneNumber) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    _currentDriver = Driver(
      id: 'driver_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      phoneNumber: phoneNumber,
      walletAddress: phoneNumber, // Driver's Telebirr account
    );
    
    return _currentDriver!;
  }

  Driver? getCurrentDriver() => _currentDriver;

  // Session operations
  Future<Session> startTrip() async {
    if (_currentDriver == null) {
      throw Exception('Driver not logged in');
    }

    await Future.delayed(const Duration(seconds: 1));

    _currentSession = Session(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      startTime: DateTime.now(),
      payments: [],
      isActive: true,
    );

    // Start generating mock payments based on configuration
    _startPaymentGeneration();

    return _currentSession!;
  }

  Future<Session> endTrip() async {
    if (_currentSession == null || !_currentSession!.isActive) {
      throw Exception('No active session');
    }

    await Future.delayed(const Duration(seconds: 1));

    // Stop payment generation
    _paymentTimer?.cancel();

    // End the session
    final endedSession = Session(
      id: _currentSession!.id,
      startTime: _currentSession!.startTime,
      endTime: DateTime.now(),
      payments: List.from(_currentSession!.payments),
      isActive: false,
    );

    // Add to sessions history
    _sessions.add(endedSession);
    _currentSession = null;

    return endedSession;
  }

  Session? getCurrentSession() => _currentSession;

  List<Session> getSessionsHistory() => List.from(_sessions);

  // Payment generation with Platform as Intermediary
  void _startPaymentGeneration() {
    _paymentTimer = Timer.periodic(
      Duration(seconds: TelebirrConfig.mockPaymentIntervalSeconds), 
      (timer) async {
        if (_currentSession != null && _currentSession!.isActive) {
          await _generatePlatformPayment();
        } else {
          timer.cancel();
        }
      }
    );
  }

  Future<void> _generatePlatformPayment() async {
    if (_currentSession == null || _currentDriver == null) return;

    final amount = TelebirrConfig.minPaymentAmount + 
        _random.nextDouble() * (TelebirrConfig.maxPaymentAmount - TelebirrConfig.minPaymentAmount);
    final customerName = _getRandomCustomerName();

    try {
      // Generate merchant QR code pointing to platform account
      final qrRequest = await _telebirrService.generateMerchantQRCode(
        driverId: _currentDriver!.id,
        sessionId: _currentSession!.id,
        amount: amount,
        customerName: customerName,
      );

      if (qrRequest['success'] == true) {
        final serviceFee = amount * TelebirrConfig.serviceFeePercentage;
        final netAmount = amount - serviceFee;
        
        // Create pending payment (platform receives full amount)
        final payment = Payment(
          id: 'payment_${DateTime.now().millisecondsSinceEpoch}',
          customerName: customerName,
          amount: amount,
          timestamp: DateTime.now(),
          sessionId: _currentSession!.id,
          transactionId: qrRequest['transactionId'],
          serviceFee: serviceFee,
          netAmount: netAmount,
          paymentStatus: 'pending',
          transferStatus: 'pending',
        );

        // Add to pending payments for status checking
        _pendingPayments[qrRequest['transactionId']] = {
          'payment': payment,
          'createdAt': DateTime.now(),
          'driverId': _currentDriver!.id,
        };

        // Add payment to current session
        _currentSession = Session(
          id: _currentSession!.id,
          startTime: _currentSession!.startTime,
          endTime: _currentSession!.endTime,
          payments: [..._currentSession!.payments, payment],
          isActive: _currentSession!.isActive,
        );
      }
    } catch (e) {
      print('Error generating platform payment: $e');
    }
  }

  // Check and update payment statuses (platform receives payment)
  Future<void> checkPaymentStatuses() async {
    final completedPayments = <String>[];

    for (final entry in _pendingPayments.entries) {
      final transactionId = entry.key;
      final paymentData = entry.value;
      final payment = paymentData['payment'] as Payment;
      final createdAt = paymentData['createdAt'] as DateTime;
      final driverId = paymentData['driverId'] as String;

      // Check if payment is older than timeout period
      if (DateTime.now().difference(createdAt).inMinutes > TelebirrConfig.paymentTimeoutMinutes) {
        // Mark as failed if timeout
        _updatePaymentStatus(transactionId, 'failed');
        completedPayments.add(transactionId);
        continue;
      }

      try {
        final statusResult = await _telebirrService.checkMockPaymentStatus(transactionId);
        
        if (statusResult['success'] == true) {
          if (statusResult['status'] == 'completed') {
            // Platform received payment, now transfer to driver
            await _transferToDriver(transactionId, payment, driverId);
            completedPayments.add(transactionId);
          }
        }
      } catch (e) {
        print('Error checking payment status: $e');
      }
    }

    // Remove completed payments from pending list
    for (final transactionId in completedPayments) {
      _pendingPayments.remove(transactionId);
    }
  }

  // Transfer net amount to driver after platform receives payment
  Future<void> _transferToDriver(String transactionId, Payment payment, String driverId) async {
    try {
      // Update payment status to completed (platform received payment)
      _updatePaymentStatus(transactionId, 'completed');
      
      // Transfer net amount to driver
      final transferResult = await _telebirrService.transferToDriver(
        driverPhoneNumber: _currentDriver!.phoneNumber,
        netAmount: payment.calculatedNetAmount,
        transactionId: transactionId,
        driverId: driverId,
      );

      if (transferResult['success'] == true) {
        // Update payment with transfer completed
        _updatePaymentTransfer(transactionId, 'completed');
      } else {
        // Mark transfer as failed
        _updatePaymentTransfer(transactionId, 'failed');
      }
    } catch (e) {
      print('Error transferring to driver: $e');
      _updatePaymentTransfer(transactionId, 'failed');
    }
  }

  void _updatePaymentStatus(String transactionId, String status) {
    if (_currentSession == null) return;

    final updatedPayments = _currentSession!.payments.map((payment) {
      if (payment.transactionId == transactionId) {
        return payment.copyWith(paymentStatus: status);
      }
      return payment;
    }).toList();

    _currentSession = Session(
      id: _currentSession!.id,
      startTime: _currentSession!.startTime,
      endTime: _currentSession!.endTime,
      payments: updatedPayments,
      isActive: _currentSession!.isActive,
    );
  }

  void _updatePaymentTransfer(String transactionId, String transferStatus) {
    if (_currentSession == null) return;

    final updatedPayments = _currentSession!.payments.map((payment) {
      if (payment.transactionId == transactionId) {
        return payment.copyWith(
          transferStatus: transferStatus,
          transferTimestamp: transferStatus == 'completed' ? DateTime.now() : null,
        );
      }
      return payment;
    }).toList();

    _currentSession = Session(
      id: _currentSession!.id,
      startTime: _currentSession!.startTime,
      endTime: _currentSession!.endTime,
      payments: updatedPayments,
      isActive: _currentSession!.isActive,
    );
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
    return names[_random.nextInt(names.length)];
  }

  // Cleanup
  void dispose() {
    _paymentTimer?.cancel();
  }
} 