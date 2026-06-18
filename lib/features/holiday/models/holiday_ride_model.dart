class HolidayRideModel {
  HolidayRideModel({
    required this.id,
    required this.pickupLocation,
    required this.dropLocation,
    required this.fare,
    required this.rideStatus,
    required this.bookingTime,
    required this.driverId,
    required this.passengerId,
    required this.estimatedTime,
  });

  factory HolidayRideModel.fromJson(Map<String, dynamic> json) => HolidayRideModel(
        id: json['id'] as String,
        pickupLocation: json['pickupLocation'] as String,
        dropLocation: json['dropLocation'] as String,
        fare: (json['fare'] as num).toDouble(),
        rideStatus: json['rideStatus'] as String,
        bookingTime: DateTime.parse(json['bookingTime'] as String),
        driverId: json['driverId'] as String,
        passengerId: json['passengerId'] as String,
        estimatedTime: json['estimatedTime'] as int,
      );
  final String id;
  final String pickupLocation;
  final String dropLocation;
  final double fare;
  final String rideStatus;
  final DateTime bookingTime;
  final String driverId;
  final String passengerId;
  final int estimatedTime;

  Map<String, dynamic> toJson() => {
        'id': id,
        'pickupLocation': pickupLocation,
        'dropLocation': dropLocation,
        'fare': fare,
        'rideStatus': rideStatus,
        'bookingTime': bookingTime.toIso8601String(),
        'driverId': driverId,
        'passengerId': passengerId,
        'estimatedTime': estimatedTime,
      };
}
