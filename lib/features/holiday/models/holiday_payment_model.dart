class HolidayPaymentModel {
  HolidayPaymentModel({
    required this.id,
    required this.rideId,
    required this.userId,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.paymentTime,
    required this.transactionId,
  });

  factory HolidayPaymentModel.fromJson(Map<String, dynamic> json) =>
      HolidayPaymentModel(
        id: json['id'] as String,
        rideId: json['rideId'] as String,
        userId: json['userId'] as String,
        amount: (json['amount'] as num).toDouble(),
        paymentMethod: json['paymentMethod'] as String,
        status: json['status'] as String,
        paymentTime: DateTime.parse(json['paymentTime'] as String),
        transactionId: json['transactionId'] as String,
      );
  final String id;
  final String rideId;
  final String userId;
  final double amount;
  final String paymentMethod;
  final String status;
  final DateTime paymentTime;
  final String transactionId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'rideId': rideId,
        'userId': userId,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'status': status,
        'paymentTime': paymentTime.toIso8601String(),
        'transactionId': transactionId,
      };
}
