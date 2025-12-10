import 'payment.dart';

class Session {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final List<Payment> payments;
  final bool isActive;

  Session({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.payments,
    required this.isActive,
  });

  double get totalEarnings {
    return payments.fold(0.0, (sum, payment) => sum + payment.amount);
  }

  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      payments: (json['payments'] as List)
          .map((payment) => Payment.fromJson(payment))
          .toList(),
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'payments': payments.map((payment) => payment.toJson()).toList(),
      'isActive': isActive,
    };
  }
} 