class Payment {
  final String id;
  final String customerName;
  final double amount;
  final DateTime timestamp;
  final String sessionId;
  final String? transactionId; // Telebirr transaction ID
  final double? serviceFee; // Service fee deducted by platform
  final double? netAmount; // Amount transferred to driver (amount - serviceFee)
  final String? paymentStatus; // Payment status (pending, completed, failed)
  final String? customerPhone; // Customer's phone number
  final String? transferStatus; // Transfer status to driver (pending, completed, failed)
  final DateTime? transferTimestamp; // When transfer to driver was completed

  Payment({
    required this.id,
    required this.customerName,
    required this.amount,
    required this.timestamp,
    required this.sessionId,
    this.transactionId,
    this.serviceFee,
    this.netAmount,
    this.paymentStatus,
    this.customerPhone,
    this.transferStatus,
    this.transferTimestamp,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      customerName: json['customerName'],
      amount: json['amount'].toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      sessionId: json['sessionId'],
      transactionId: json['transactionId'],
      serviceFee: json['serviceFee']?.toDouble(),
      netAmount: json['netAmount']?.toDouble(),
      paymentStatus: json['paymentStatus'],
      customerPhone: json['customerPhone'],
      transferStatus: json['transferStatus'],
      transferTimestamp: json['transferTimestamp'] != null 
          ? DateTime.parse(json['transferTimestamp']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'sessionId': sessionId,
      'transactionId': transactionId,
      'serviceFee': serviceFee,
      'netAmount': netAmount,
      'paymentStatus': paymentStatus,
      'customerPhone': customerPhone,
      'transferStatus': transferStatus,
      'transferTimestamp': transferTimestamp?.toIso8601String(),
    };
  }

  // Create a copy with updated fields
  Payment copyWith({
    String? id,
    String? customerName,
    double? amount,
    DateTime? timestamp,
    String? sessionId,
    String? transactionId,
    double? serviceFee,
    double? netAmount,
    String? paymentStatus,
    String? customerPhone,
    String? transferStatus,
    DateTime? transferTimestamp,
  }) {
    return Payment(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      sessionId: sessionId ?? this.sessionId,
      transactionId: transactionId ?? this.transactionId,
      serviceFee: serviceFee ?? this.serviceFee,
      netAmount: netAmount ?? this.netAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      customerPhone: customerPhone ?? this.customerPhone,
      transferStatus: transferStatus ?? this.transferStatus,
      transferTimestamp: transferTimestamp ?? this.transferTimestamp,
    );
  }

  // Calculate service fee
  double get calculatedServiceFee => amount * 0.05; // 5% service fee

  // Get net amount transferred to driver
  double get calculatedNetAmount => amount - calculatedServiceFee;

  // Check if payment is completed and transferred to driver
  bool get isCompletedAndTransferred => 
      paymentStatus == 'completed' && transferStatus == 'completed';

  // Check if payment is pending transfer to driver
  bool get isPendingTransfer => 
      paymentStatus == 'completed' && transferStatus == 'pending';
} 