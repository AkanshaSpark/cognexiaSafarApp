class HolidayModel {
  HolidayModel({
    required this.id,
    required this.name,
    required this.vehicleType,
    required this.basePrice,
    required this.pricePerKm,
    required this.pricePerMin,
    required this.imageUrl,
    required this.capacity,
    required this.description,
    required this.amenities,
  });

  factory HolidayModel.fromJson(Map<String, dynamic> json) => HolidayModel(
        id: json['id'] as String,
        name: json['name'] as String,
        vehicleType: json['vehicleType'] as String,
        basePrice: (json['basePrice'] as num).toDouble(),
        pricePerKm: (json['pricePerKm'] as num).toDouble(),
        pricePerMin: (json['pricePerMin'] as num).toDouble(),
        imageUrl: json['imageUrl'] as String,
        capacity: json['capacity'] as int,
        description: json['description'] as String,
        amenities: List<String>.from(json['amenities'] as List),
      );
  final String id;
  final String name;
  final String vehicleType; // sedan, suv, premium
  final double basePrice;
  final double pricePerKm;
  final double pricePerMin;
  final String imageUrl;
  final int capacity;
  final String description;
  final List<String> amenities;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'vehicleType': vehicleType,
        'basePrice': basePrice,
        'pricePerKm': pricePerKm,
        'pricePerMin': pricePerMin,
        'imageUrl': imageUrl,
        'capacity': capacity,
        'description': description,
        'amenities': amenities,
      };
}
