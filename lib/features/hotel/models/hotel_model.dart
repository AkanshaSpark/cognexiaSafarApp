// ============================================================
//  hotel_model.dart
//  All data models for Hotel Module
// ============================================================

class HotelModel {
  final String id;
  final String name;
  final String location;
  final String city;
  final String country;
  final String address;
  final double rating;
  final int reviewCount;
  final double pricePerNight;
  final String currency;
  final List<String> images;
  final Map<String, List<String>> imageCategories;
  final String description;
  final List<String> amenities;
  final HotelCategory category;
  final int starRating;
  final bool isAvailable;
  final double distanceFromCenter;
  final GeoLocation geoLocation;
  final List<RoomType> roomTypes;
  final HotelPolicy policy;

  const HotelModel({
    required this.id,
    required this.name,
    required this.location,
    required this.city,
    required this.country,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.pricePerNight,
    this.currency = '₹',
    required this.images,
    this.imageCategories = const {},
    required this.description,
    required this.amenities,
    required this.category,
    required this.starRating,
    this.isAvailable = true,
    required this.distanceFromCenter,
    required this.geoLocation,
    required this.roomTypes,
    required this.policy,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'],
      name: json['name'],
      location: json['location'],
      city: json['city'],
      country: json['country'],
      address: json['address'],
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'],
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      currency: json['currency'] ?? '₹',
      images: List<String>.from(json['images']),
      description: json['description'],
      amenities: List<String>.from(json['amenities']),
      imageCategories: (json['imageCategories'] as Map<String, dynamic>?)
              ?.map((key, value) => MapEntry(
                    key,
                    List<String>.from(value as List<dynamic>),
                  )) ??
          {},
      category: HotelCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => HotelCategory.hotel,
      ),
      starRating: json['starRating'],
      isAvailable: json['isAvailable'] ?? true,
      distanceFromCenter: (json['distanceFromCenter'] as num).toDouble(),
      geoLocation: GeoLocation.fromJson(json['geoLocation']),
      roomTypes:
          (json['roomTypes'] as List).map((r) => RoomType.fromJson(r)).toList(),
      policy: HotelPolicy.fromJson(json['policy']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'city': city,
        'country': country,
        'address': address,
        'rating': rating,
        'reviewCount': reviewCount,
        'pricePerNight': pricePerNight,
        'currency': currency,
        'images': images,
        'imageCategories': imageCategories,
        'description': description,
        'amenities': amenities,
        'category': category.name,
        'starRating': starRating,
        'isAvailable': isAvailable,
        'distanceFromCenter': distanceFromCenter,
        'geoLocation': geoLocation.toJson(),
        'roomTypes': roomTypes.map((r) => r.toJson()).toList(),
        'policy': policy.toJson(),
      };
}

enum HotelCategory { hotel, resort, villa, hostel, apartment, boutique }

class GeoLocation {
  final double latitude;
  final double longitude;

  const GeoLocation({required this.latitude, required this.longitude});

  factory GeoLocation.fromJson(Map<String, dynamic> json) =>
      GeoLocation(latitude: json['latitude'], longitude: json['longitude']);

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };
}

class RoomType {
  final String id;
  final String name;
  final String description;
  final double price;
  final int maxOccupancy;
  final int bedCount;
  final String bedType;
  final double roomSize;
  final List<String> amenities;
  final List<String> images;
  final bool isAvailable;
  final int availableRooms;

  const RoomType({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.maxOccupancy,
    required this.bedCount,
    required this.bedType,
    required this.roomSize,
    required this.amenities,
    required this.images,
    this.isAvailable = true,
    required this.availableRooms,
  });

  factory RoomType.fromJson(Map<String, dynamic> json) => RoomType(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        price: (json['price'] as num).toDouble(),
        maxOccupancy: json['maxOccupancy'],
        bedCount: json['bedCount'],
        bedType: json['bedType'],
        roomSize: (json['roomSize'] as num).toDouble(),
        amenities: List<String>.from(json['amenities']),
        images: List<String>.from(json['images']),
        isAvailable: json['isAvailable'] ?? true,
        availableRooms: json['availableRooms'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'maxOccupancy': maxOccupancy,
        'bedCount': bedCount,
        'bedType': bedType,
        'roomSize': roomSize,
        'amenities': amenities,
        'images': images,
        'isAvailable': isAvailable,
        'availableRooms': availableRooms,
      };
}

class HotelPolicy {
  final String checkIn;
  final String checkOut;
  final bool freeCancellation;
  final String cancellationPolicy;
  final bool petsAllowed;
  final bool smokingAllowed;
  final String ageRestriction;
  final String paymentPolicy;

  const HotelPolicy({
    required this.checkIn,
    required this.checkOut,
    required this.freeCancellation,
    required this.cancellationPolicy,
    required this.petsAllowed,
    required this.smokingAllowed,
    required this.ageRestriction,
    required this.paymentPolicy,
  });

  factory HotelPolicy.fromJson(Map<String, dynamic> json) => HotelPolicy(
        checkIn: json['checkIn'],
        checkOut: json['checkOut'],
        freeCancellation: json['freeCancellation'],
        cancellationPolicy: json['cancellationPolicy'],
        petsAllowed: json['petsAllowed'],
        smokingAllowed: json['smokingAllowed'],
        ageRestriction: json['ageRestriction'],
        paymentPolicy: json['paymentPolicy'],
      );

  Map<String, dynamic> toJson() => {
        'checkIn': checkIn,
        'checkOut': checkOut,
        'freeCancellation': freeCancellation,
        'cancellationPolicy': cancellationPolicy,
        'petsAllowed': petsAllowed,
        'smokingAllowed': smokingAllowed,
        'ageRestriction': ageRestriction,
        'paymentPolicy': paymentPolicy,
      };
}

class HotelSearchQuery {
  final String city;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final int rooms;
  final int hours;
  double? minPrice;
  double? maxPrice;
  int? minStarRating;
  List<String>? amenities;
  HotelCategory? category;
  String sortBy;

  HotelSearchQuery({
    required this.city,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    this.children = 0,
    this.rooms = 1,
    this.hours = 0,
    this.minPrice,
    this.maxPrice,
    this.minStarRating,
    this.amenities,
    this.category,
    this.sortBy = 'popularity',
  });

  int get nights => checkOut.difference(checkIn).inDays;

  int get totalBookingUnits => hours > 0 ? hours : nights;

  String get durationLabel {
    final nightText = '$nights Night${nights > 1 ? 's' : ''}';
    final hourText = '$hours Hour${hours > 1 ? 's' : ''}';
    if (hours > 0) {
      return '$nightText, $hourText';
    }
    return nightText;
  }
}

class HotelBooking {
  final String bookingId;
  final HotelModel hotel;
  final RoomType roomType;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final int rooms;
  final double totalPrice;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final BookingStatus status;
  final DateTime bookedAt;
  final String? specialRequests;
  final String? paymentMethod;
  final String? transactionId;
  final String? paymentId;
  final String? orderId;
  final DateTime? paidAt;

  const HotelBooking({
    required this.bookingId,
    required this.hotel,
    required this.roomType,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
    required this.rooms,
    required this.totalPrice,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.status,
    required this.bookedAt,
    this.specialRequests,
    this.paymentMethod,
    this.transactionId,
    this.paymentId,
    this.orderId,
    this.paidAt,
  });

  int get nights => checkOut.difference(checkIn).inDays;

  HotelBooking copyWith({
    String? bookingId,
    HotelModel? hotel,
    RoomType? roomType,
    DateTime? checkIn,
    DateTime? checkOut,
    int? adults,
    int? children,
    int? rooms,
    double? totalPrice,
    String? guestName,
    String? guestEmail,
    String? guestPhone,
    BookingStatus? status,
    DateTime? bookedAt,
    String? specialRequests,
    String? paymentMethod,
    String? transactionId,
    String? paymentId,
    String? orderId,
    DateTime? paidAt,
  }) {
    return HotelBooking(
      bookingId: bookingId ?? this.bookingId,
      hotel: hotel ?? this.hotel,
      roomType: roomType ?? this.roomType,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      adults: adults ?? this.adults,
      children: children ?? this.children,
      rooms: rooms ?? this.rooms,
      totalPrice: totalPrice ?? this.totalPrice,
      guestName: guestName ?? this.guestName,
      guestEmail: guestEmail ?? this.guestEmail,
      guestPhone: guestPhone ?? this.guestPhone,
      status: status ?? this.status,
      bookedAt: bookedAt ?? this.bookedAt,
      specialRequests: specialRequests ?? this.specialRequests,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      paidAt: paidAt ?? this.paidAt,
    );
  }
}

enum BookingStatus { confirmed, pending, cancelled, completed }

// ---- Dummy Data for UI Development ----
class HotelDummyData {
  static List<HotelModel> getHotels() {
    return [
      HotelModel(
        id: 'h001',
        name: 'The Taj Mahal Palace',
        location: 'Colaba, Mumbai',
        city: 'Mumbai',
        country: 'India',
        address: 'Apollo Bunder, Colaba, Mumbai, Maharashtra 400001',
        rating: 4.8,
        reviewCount: 3254,
        pricePerNight: 18000,
        images: [
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800', // Exterior/Lobby
          'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800', // Bedroom
          'https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?w=800', // Bathroom
          'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800', // Dining Hall
          'https://images.unsplash.com/photo-1455587734955-081b22074882?w=800', // Living Area
          'https://images.unsplash.com/photo-1576519504580-146dfc2c4ddf?w=800', // Pool Area
          'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800', // Reception
          'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800', // Room Detail
        ],
        imageCategories: {
          'Room': [
            'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=1200',
            'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=1200',
          ],
          'Bathroom': [
            'https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?w=1200',
          ],
          'Swimming Pool': [
            'https://images.unsplash.com/photo-1576519504580-146dfc2c4ddf?w=1200',
          ],
          'Restaurant': [
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1200',
          ],
          'Lobby': [
            'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=1200',
          ],
          'Facade': [
            'https://images.unsplash.com/photo-1455587734955-081b22074882?w=1200',
          ],
          'Common Area': [
            'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=1200',
          ],
        },
        description:
            'An iconic luxury hotel overlooking the Gateway of India, offering world-class amenities, fine dining, and unmatched hospitality since 1903.',
        amenities: [
          'Free WiFi',
          'Swimming Pool',
          'Spa',
          'Gym',
          'Restaurant',
          'Bar',
          'Room Service',
          'Concierge',
          'Valet Parking',
          'Business Center'
        ],
        category: HotelCategory.hotel,
        starRating: 5,
        distanceFromCenter: 0.5,
        geoLocation: const GeoLocation(latitude: 18.9219, longitude: 72.8331),
        roomTypes: [
          RoomType(
            id: 'r001',
            name: 'Deluxe Room',
            description: 'Elegant room with city or sea view',
            price: 18000,
            maxOccupancy: 2,
            bedCount: 1,
            bedType: 'King',
            roomSize: 42,
            amenities: ['AC', 'TV', 'Mini Bar', 'Safe', 'Bathtub'],
            images: [
              'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'
            ],
            availableRooms: 5,
          ),
          RoomType(
            id: 'r002',
            name: 'Suite',
            description: 'Luxurious suite with panoramic sea view',
            price: 45000,
            maxOccupancy: 3,
            bedCount: 1,
            bedType: 'King',
            roomSize: 85,
            amenities: [
              'AC',
              'TV',
              'Mini Bar',
              'Safe',
              'Bathtub',
              'Living Area',
              'Butler'
            ],
            images: [
              'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'
            ],
            availableRooms: 2,
          ),
        ],
        policy: const HotelPolicy(
          checkIn: '2:00 PM',
          checkOut: '12:00 PM',
          freeCancellation: true,
          cancellationPolicy:
              'Free cancellation up to 48 hours before check-in',
          petsAllowed: false,
          smokingAllowed: false,
          ageRestriction: '18+',
          paymentPolicy: 'Pay at hotel',
        ),
      ),
      HotelModel(
        id: 'h002',
        name: 'ITC Gardenia',
        location: 'Residency Road, Bengaluru',
        city: 'Bengaluru',
        country: 'India',
        address: '1, Residency Road, Bengaluru, Karnataka 560025',
        rating: 4.6,
        reviewCount: 1872,
        pricePerNight: 12500,
        images: [
          'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800', // Exterior
          'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800', // Bedroom
          'https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?w=800', // Bathroom
          'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800', // Dining
          'https://images.unsplash.com/photo-1455587734955-081b22074882?w=800', // Suite
          'https://images.unsplash.com/photo-1576519504580-146dfc2c4ddf?w=800', // Garden/Pool
          'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800', // Lobby
          'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800', // Room View
        ],
        imageCategories: {
          'Room': [
            'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=1200',
            'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=1200',
          ],
          'Bathroom': [
            'https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?w=1200',
          ],
          'Swimming Pool': [
            'https://images.unsplash.com/photo-1576519504580-146dfc2c4ddf?w=1200',
          ],
          'Restaurant': [
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1200',
          ],
          'Facade': [
            'https://images.unsplash.com/photo-1455587734955-081b22074882?w=1200',
          ],
          'Lobby': [
            'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=1200',
          ],
        },
        description:
            'A green luxury hotel in the heart of Bengaluru, known for its sustainable practices, lush gardens, and excellent dining.',
        amenities: [
          'Free WiFi',
          'Swimming Pool',
          'Spa',
          'Gym',
          'Restaurant',
          'Bar',
          'Room Service',
          'Parking',
          'Business Center'
        ],
        category: HotelCategory.hotel,
        starRating: 5,
        distanceFromCenter: 1.2,
        geoLocation: const GeoLocation(latitude: 12.9716, longitude: 77.5946),
        roomTypes: [
          RoomType(
            id: 'r003',
            name: 'Superior Room',
            description: 'Comfortable room with garden view',
            price: 12500,
            maxOccupancy: 2,
            bedCount: 1,
            bedType: 'Queen',
            roomSize: 38,
            amenities: ['AC', 'TV', 'Mini Bar', 'Safe'],
            images: [
              'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'
            ],
            availableRooms: 8,
          ),
        ],
        policy: const HotelPolicy(
          checkIn: '3:00 PM',
          checkOut: '11:00 AM',
          freeCancellation: true,
          cancellationPolicy:
              'Free cancellation up to 24 hours before check-in',
          petsAllowed: true,
          smokingAllowed: false,
          ageRestriction: '18+',
          paymentPolicy: 'Pay now or at hotel',
        ),
      ),
      HotelModel(
        id: 'h003',
        name: 'Leela Palace',
        location: 'Chanakyapuri, New Delhi',
        city: 'New Delhi',
        country: 'India',
        address: 'Diplomatic Enclave, Chanakyapuri, New Delhi 110023',
        rating: 4.9,
        reviewCount: 2108,
        pricePerNight: 22000,
        images: [
          'https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800', // Palace Exterior
          'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800', // Grand Bedroom
          'https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?w=800', // Luxury Bathroom
          'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800', // Fine Dining
          'https://images.unsplash.com/photo-1455587734955-081b22074882?w=800', // Grand Hall
          'https://images.unsplash.com/photo-1576519504580-146dfc2c4ddf?w=800', // Resort Pool
          'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800', // Main Lobby
          'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800', // Luxury Suite
          'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800', // Entrance Hall
        ],
        imageCategories: {
          'Room': [
            'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=1200',
            'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=1200',
          ],
          'Bathroom': [
            'https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?w=1200',
          ],
          'Swimming Pool': [
            'https://images.unsplash.com/photo-1576519504580-146dfc2c4ddf?w=1200',
          ],
          'Restaurant': [
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1200',
          ],
          'Facade': [
            'https://images.unsplash.com/photo-1455587734955-081b22074882?w=1200',
          ],
          'Entrance': [
            'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=1200',
          ],
          'Lobby': [
            'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=1200',
          ],
          'Common Area': [
            'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=1200',
          ],
        },
        description:
            'Grandeur and elegance define this palace-style hotel in the diplomatic enclave of New Delhi, with opulent interiors and exemplary service.',
        amenities: [
          'Free WiFi',
          'Swimming Pool',
          'Spa',
          'Gym',
          'Multiple Restaurants',
          'Bar',
          'Room Service',
          'Valet Parking',
          'Business Center',
          'Butler'
        ],
        category: HotelCategory.resort,
        starRating: 5,
        distanceFromCenter: 3.0,
        geoLocation: const GeoLocation(latitude: 28.5987, longitude: 77.1884),
        roomTypes: [
          RoomType(
            id: 'r004',
            name: 'Grand Deluxe Room',
            description: 'Opulent room with garden or pool view',
            price: 22000,
            maxOccupancy: 2,
            bedCount: 1,
            bedType: 'King',
            roomSize: 55,
            amenities: [
              'AC',
              'TV',
              'Mini Bar',
              'Safe',
              'Bathtub',
              'Walk-in Closet'
            ],
            images: [
              'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'
            ],
            availableRooms: 4,
          ),
        ],
        policy: const HotelPolicy(
          checkIn: '2:00 PM',
          checkOut: '12:00 PM',
          freeCancellation: false,
          cancellationPolicy: 'Non-refundable',
          petsAllowed: false,
          smokingAllowed: false,
          ageRestriction: '21+',
          paymentPolicy: 'Pay now',
        ),
      ),
    ];
  }
}
