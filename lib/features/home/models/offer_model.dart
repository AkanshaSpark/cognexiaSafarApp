class OfferModel {
  const OfferModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.category,
    required this.colorCode,
    required this.imageType,
    required this.imageUrl,
  });

  final int id;
  final String title;
  final String subtitle;
  final String buttonText;
  final String category;
  final String colorCode;
  final String imageType;
  final String imageUrl;

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] is int
        ? json['id'] as int
        : int.tryParse('${json['id']}') ?? 0;
    final imageType = _imageTypeForId(id);

    return OfferModel(
      id: id,
      title: _titleForId(id),
      subtitle: _subtitleForId(id),
      buttonText: id.isOdd ? 'BOOK NOW' : 'VIEW DETAILS',
      category: _categoryForId(id),
      colorCode: _colorForId(id),
      imageType: imageType,
      imageUrl: imageUrlForType(imageType),
    );
  }

  static String _titleForId(int id) {
    return switch (id) {
      1 => 'Zero Cancellation on IndiGo Flights',
      2 => 'Up to 10% OFF on Hotels with RuPay',
      3 => 'Char Dham Journey: 40% OFF',
      4 => 'Dream Trip with SBI Card: 15% OFF',
      5 => 'Bus Fares Starting \u20B999',
      6 => 'Holiday Packages: 30% OFF',
      7 => 'Train Tickets: Flat \u20B950 Cashback',
      8 => 'Cab Rides: First Ride FREE',
      9 => 'HDFC Card: 12% OFF on Flights',
      10 => 'Luxury Hotels: Up to 45% OFF',
      11 => 'Rajasthan Tour Package: 35% OFF',
      12 => 'Volvo Bus: \u20B9199 Starting Fare',
      13 => 'Vande Bharat Express: 20% OFF',
      14 => 'Airport Cab: Flat \u20B9299',
      15 => 'Axis Bank: Buy 1 Get 1 Flight',
      16 => 'Goa Beach Resort: 50% OFF',
      17 => 'Kerala Backwaters Package',
      18 => 'Sleeper Bus: \u20B9399 All Routes',
      19 => 'Shatabdi Express: Early Bird 25% OFF',
      20 => 'Outstation Cab: 20% OFF',
      _ => 'Exclusive Travel Deal',
    };
  }

  static String _subtitleForId(int id) {
    return switch (id) {
      1 => 'Exclusively on CognexiaSafar',
      2 => 'On flights and hotels booking',
      3 => 'On stays, buses, cabs and flights',
      4 => 'On flights and hotels booking',
      5 => 'Comfortable rides pocket-friendly',
      6 => 'Curated itineraries family & couples',
      7 => 'On all train bookings above \u20B9300',
      8 => 'Up to \u20B9200 OFF on first cab booking',
      9 => 'On domestic and international flights',
      10 => '5-star stays at 3-star prices',
      11 => '6 nights 7 days all inclusive',
      12 => 'Mumbai to Pune, Goa and more',
      13 => 'Book early and save more',
      14 => 'To and from all major airports',
      15 => 'On select domestic routes',
      16 => 'Limited rooms, book fast!',
      17 => 'Houseboat stay + sightseeing included',
      18 => 'AC sleeper at non-AC prices',
      19 => 'Book 30 days in advance',
      20 => 'One way and round trip available',
      _ => 'Limited time offer',
    };
  }

  static String _categoryForId(int id) {
    return switch (id) {
      1 || 4 || 9 || 15 => 'Flights',
      2 || 10 || 16 => 'Hotels',
      3 || 6 || 11 || 17 => 'Holidays',
      5 || 12 || 18 => 'Buses',
      7 || 13 || 19 => 'Trains',
      8 || 14 || 20 => 'Cabs',
      _ => 'On the Rise',
    };
  }

  static String _imageTypeForId(int id) {
    return switch (id) {
      1 || 4 || 9 || 15 => 'Flights',
      2 || 10 || 16 => 'Hotels',
      3 || 6 || 11 || 17 => 'Holidays',
      5 || 12 || 18 => 'Buses',
      7 || 13 || 19 => 'Trains',
      8 || 14 || 20 => 'Cabs',
      _ => 'Default',
    };
  }

  static String imageUrlForType(String imageType) {
    return switch (imageType) {
      'Flights' =>
        'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=300',
      'Hotels' =>
        'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=300',
      'Buses' =>
        'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=300',
      'Trains' =>
        'https://images.unsplash.com/photo-1474487548417-781cb71495f3?w=300',
      'Holidays' =>
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=300',
      'Cabs' =>
        'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=300',
      _ => 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=300',
    };
  }

  static String _colorForId(int id) {
    const colors = ['#E3F0FF', '#FFF3E0', '#E8F5E9', '#FCE4EC'];
    return colors[(id - 1).abs() % colors.length];
  }
}
