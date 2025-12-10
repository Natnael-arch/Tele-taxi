class Driver {
  final String id;
  final String name;
  final String phoneNumber;
  final String walletAddress;

  Driver({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.walletAddress,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      walletAddress: json['walletAddress'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'walletAddress': walletAddress,
    };
  }
} 