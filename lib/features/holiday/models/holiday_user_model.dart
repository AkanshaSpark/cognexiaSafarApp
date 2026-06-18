class HolidayUserModel {
  HolidayUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.profileImageUrl,
    required this.rating,
    required this.savedLocations,
  });

  factory HolidayUserModel.fromJson(Map<String, dynamic> json) => HolidayUserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String,
        profileImageUrl: json['profileImageUrl'] as String,
        rating: (json['rating'] as num).toDouble(),
        savedLocations: List<String>.from(json['savedLocations'] as List),
      );
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String profileImageUrl;
  final double rating;
  final List<String> savedLocations;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'profileImageUrl': profileImageUrl,
        'rating': rating,
        'savedLocations': savedLocations,
      };
}
