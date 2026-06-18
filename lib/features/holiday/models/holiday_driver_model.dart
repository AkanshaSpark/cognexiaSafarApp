class HolidayDriverModel {
  HolidayDriverModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.profileImageUrl,
    required this.rating,
    required this.totalRides,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.licenseNumber,
    required this.isAvailable,
  });

  factory HolidayDriverModel.fromJson(Map<String, dynamic> json) => HolidayDriverModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String,
        profileImageUrl: json['profileImageUrl'] as String,
        rating: (json['rating'] as num).toDouble(),
        totalRides: json['totalRides'] as int,
        vehicleType: json['vehicleType'] as String,
        vehicleNumber: json['vehicleNumber'] as String,
        licenseNumber: json['licenseNumber'] as String,
        isAvailable: json['isAvailable'] as bool,
      );
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String profileImageUrl;
  final double rating;
  final int totalRides;
  final String vehicleType;
  final String vehicleNumber;
  final String licenseNumber;
  final bool isAvailable;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'profileImageUrl': profileImageUrl,
        'rating': rating,
        'totalRides': totalRides,
        'vehicleType': vehicleType,
        'vehicleNumber': vehicleNumber,
        'licenseNumber': licenseNumber,
        'isAvailable': isAvailable,
      };
}
