// TODO: Connect real API later

class HotelApiResult<T> {
  final T? data;
  final String? error;
  final bool isFallback;

  const HotelApiResult.success(this.data, {this.isFallback = false})
      : error = null;
  const HotelApiResult.failure(this.error)
      : data = null,
        isFallback = false;

  bool get isSuccess => error == null;
}

class HotelApiClient {
  HotelApiClient._();

  static final HotelApiClient instance = HotelApiClient._();

  Future<HotelApiResult<Map<String, dynamic>>> searchHotels({
    required String checkInDate,
    required String checkOutDate,
    required int noOfNights,
    required int destinationCityId,
    required int adults,
    required int children,
    required List<int> childAges,
    required int noOfRooms,
    required int minRating,
    required int maxRating,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return HotelApiResult.success({
      'searchTokenId': 'DUMMY-HOTEL-SEARCH',
      'hotels': _dummyHotels,
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> getHotelInfo({
    required String searchTokenId,
    required String resultIndex,
    required int hotelCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final hotel = _dummyHotels.firstWhere(
      (item) => item['hotelCode'] == hotelCode,
      orElse: () => _dummyHotels.first,
    );
    return HotelApiResult.success({
      'hotelName': hotel['hotelName'],
      'address': hotel['address'],
      'description':
          'A comfortable dummy hotel stay with curated rooms and helpful service.',
      'starRating': hotel['starRating'],
      'facilities': <String>[
        'Free WiFi',
        'Breakfast Available',
        '24x7 Front Desk',
        'Room Service',
      ],
    }, isFallback: true);
  }

  Future<HotelApiResult<List<Map<String, dynamic>>>> getHotelRooms({
    required String searchTokenId,
    required String resultIndex,
    required int hotelCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return HotelApiResult.success(_dummyRooms, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> blockRoom({
    required String searchTokenId,
    required dynamic resultIndex,
    required int hotelCode,
    required String hotelName,
    required int roomIndex,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return HotelApiResult.success({
      'blocked': true,
      'hotelCode': hotelCode,
      'hotelName': hotelName,
      'roomIndex': roomIndex,
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> book({
    required String searchTokenId,
    required dynamic resultIndex,
    required int hotelCode,
    required String hotelName,
    required int roomIndex,
    required String title,
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return HotelApiResult.success({
      'BookingId': DateTime.now().millisecondsSinceEpoch % 100000,
      'Status': 'Confirmed',
      'HotelCode': hotelCode,
      'HotelName': hotelName,
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> generateVoucher({
    required String searchTokenId,
    required int bookingId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return HotelApiResult.success({
      'BookingId': bookingId,
      'VoucherUrl': '',
      'Status': 'Generated',
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> getBookingDetail({
    required String searchTokenId,
    required int bookingId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return HotelApiResult.success({
      'BookingId': bookingId,
      'Status': 'Confirmed',
      'Message': 'Dummy booking detail',
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> cancelRequest({
    required String searchTokenId,
    required int bookingId,
    required String remarks,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return HotelApiResult.success({
      'CancelRequestId': DateTime.now().millisecondsSinceEpoch % 10000,
      'BookingId': bookingId,
      'Status': 'Cancellation Requested',
      'Remarks': remarks,
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> refundRequest({
    required String searchTokenId,
    required int bookingId,
    required int cancelRequestId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return HotelApiResult.success({
      'RefundStatus': 'Requested',
      'BookingId': bookingId,
      'CancelRequestId': cancelRequestId,
    }, isFallback: true);
  }

  Future<HotelApiResult<Map<String, dynamic>>> updateBookingDetail({
    required String searchTokenId,
    required String confirmationNo,
    required String firstName,
    required String lastName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return HotelApiResult.success({
      'Status': 'Updated',
      'ConfirmationNo': confirmationNo,
      'GuestName': '$firstName $lastName',
    }, isFallback: true);
  }

  static const List<Map<String, dynamic>> _dummyHotels = [
    {
      'hotelCode': 6657531,
      'resultIndex': 'DUMMY1',
      'hotelName': 'The Grand Horizon',
      'cityName': 'New Delhi',
      'address': 'Connaught Place, New Delhi',
      'hotelPicture': 'assets/hotel/images/hotel.jpg',
      'starRating': 4.5,
      'price': 4200,
    },
    {
      'hotelCode': 7812044,
      'resultIndex': 'DUMMY2',
      'hotelName': 'Urban Stay Residency',
      'cityName': 'New Delhi',
      'address': 'Karol Bagh, New Delhi',
      'hotelPicture':
          'assets/hotel/images/digital-lavender-style-interior-design.jpg',
      'starRating': 4.0,
      'price': 3200,
    },
  ];

  static const List<Map<String, dynamic>> _dummyRooms = [
    {
      'roomIndex': 1,
      'roomType': 'Deluxe Room',
      'mealType': 'Breakfast Included',
      'inclusion': 'Free cancellation till 24 hours',
      'isRefundable': true,
      'price': 4200,
    },
    {
      'roomIndex': 2,
      'roomType': 'Executive Room',
      'mealType': 'Room Only',
      'inclusion': 'No refund after booking',
      'isRefundable': false,
      'price': 3600,
    },
  ];
}
