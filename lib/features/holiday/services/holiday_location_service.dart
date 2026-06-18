import 'dart:math' as math;

class HolidayLocationService {
  static const List<String> supportedLocations = [
    'Connaught Place, Delhi',
    'Indira Gandhi International Airport, Delhi',
    'Karol Bagh, Delhi',
    'Saket, Delhi',
    'Dwarka, Delhi',
    'Chandni Chowk, Delhi',
    'Rohini, Delhi',
    'Lajpat Nagar, Delhi',
    'Gurgaon, Haryana',
    'Cyber City, Gurgaon',
    'Noida, Uttar Pradesh',
    'Sector 18, Noida',
    'Greater Noida, Uttar Pradesh',
    'Faridabad, Haryana',
    'Ghaziabad, Uttar Pradesh',
    'Mumbai, Maharashtra',
    'Bandra, Mumbai',
    'Andheri, Mumbai',
    'Chhatrapati Shivaji Maharaj International Airport, Mumbai',
    'Navi Mumbai, Maharashtra',
    'Thane, Maharashtra',
    'Pune, Maharashtra',
    'Hinjewadi, Pune',
    'Bangalore, Karnataka',
    'Kempegowda International Airport, Bengaluru',
    'Whitefield, Bengaluru',
    'Electronic City, Bengaluru',
    'Hyderabad, Telangana',
    'Rajiv Gandhi International Airport, Hyderabad',
    'Hitech City, Hyderabad',
    'Chennai, Tamil Nadu',
    'Chennai International Airport, Chennai',
    'Kolkata, West Bengal',
    'Netaji Subhas Chandra Bose International Airport, Kolkata',
    'Ahmedabad, Gujarat',
    'Sardar Vallabhbhai Patel International Airport, Ahmedabad',
    'Surat, Gujarat',
    'Vadodara, Gujarat',
    'Jaipur, Rajasthan',
    'Lucknow, Uttar Pradesh',
    'Kanpur, Uttar Pradesh',
    'Agra, Uttar Pradesh',
    'Varanasi, Uttar Pradesh',
    'Patna, Bihar',
    'Ranchi, Jharkhand',
    'Bhopal, Madhya Pradesh',
    'Indore, Madhya Pradesh',
    'Nagpur, Maharashtra',
    'Nashik, Maharashtra',
    'Goa',
    'Panaji, Goa',
    'Kochi, Kerala',
    'Thiruvananthapuram, Kerala',
    'Coimbatore, Tamil Nadu',
    'Madurai, Tamil Nadu',
    'Mysore, Karnataka',
    'Mangalore, Karnataka',
    'Chandigarh',
    'Mohali, Punjab',
    'Amritsar, Punjab',
    'Ludhiana, Punjab',
    'Dehradun, Uttarakhand',
    'Haridwar, Uttarakhand',
    'Shimla, Himachal Pradesh',
    'Udaipur, Rajasthan',
    'Jodhpur, Rajasthan',
    'Raipur, Chhattisgarh',
    'Bhubaneswar, Odisha',
    'Guwahati, Assam',
    'Visakhapatnam, Andhra Pradesh',
    'Vijayawada, Andhra Pradesh',
  ];

  // TODO: Connect real API later
  static Future<Map<String, dynamic>> getCurrentLocation() async {
    return {
      'latitude': 28.6139,
      'longitude': 77.2090,
      'address': 'New Delhi, India',
    };
  }

  static Future<String> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    return 'New Delhi, India';
  }

  static Future<Map<String, dynamic>> getCoordinatesFromAddress(
    String address,
  ) async {
    return {
      'latitude': 28.6139,
      'longitude': 77.2090,
      'address': address,
    };
  }

  static List<String> searchLocations(String query, {int minQueryLength = 2}) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.length < minQueryLength) return const [];

    final startsWithMatches = supportedLocations
        .where((location) => location.toLowerCase().startsWith(normalizedQuery))
        .toList();
    final containsMatches = supportedLocations
        .where(
          (location) =>
              !location.toLowerCase().startsWith(normalizedQuery) &&
              location.toLowerCase().contains(normalizedQuery),
        )
        .toList();

    return [...startsWithMatches, ...containsMatches].take(25).toList();
  }

  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadiusKm = 6371;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        (math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2));
    final c = 2 * math.asin(math.sqrt(a));
    final distance = earthRadiusKm * c;
    return distance;
  }

  static double _degreesToRadians(double degrees) =>
      degrees * (3.141592653589793 / 180);
}
