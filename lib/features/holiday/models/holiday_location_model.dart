class HolidayLocationModel {
  HolidayLocationModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  factory HolidayLocationModel.fromJson(Map<String, dynamic> json) =>
      HolidayLocationModel(
        id: json['id'] as String,
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        address: json['address'] as String,
      );
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String address;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
      };
}
