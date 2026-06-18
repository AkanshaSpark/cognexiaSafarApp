class HolidayApiService {
  // TODO: Connect real API later
  static const List<Map<String, dynamic>> _dummyHolidays = [
    {
      'id': 'Holiday-001',
      'name': 'WagonR',
      'type': 'Hatchback',
      'fare': 899,
      'image': 'assets/holiday/images/holidayimage/wagnor.jpg',
    },
    {
      'id': 'Holiday-002',
      'name': 'Innova',
      'type': 'SUV',
      'fare': 1599,
      'image': 'assets/holiday/images/holidayimage/inovo.jpg',
    },
    {
      'id': 'Holiday-003',
      'name': 'XUV',
      'type': 'Premium SUV',
      'fare': 1899,
      'image': 'assets/holiday/images/holidayimage/xuv.jpg',
    },
  ];

  static Future<Map<String, dynamic>> getRequest(String endpoint) async {
    return {
      'endpoint': endpoint,
      'data': _dummyHolidays,
    };
  }

  static Future<Map<String, dynamic>> postRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return {
      'endpoint': endpoint,
      'success': true,
      'data': body,
    };
  }

  static Future<Map<String, dynamic>> putRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return {
      'endpoint': endpoint,
      'success': true,
      'data': body,
    };
  }

  static Future<Map<String, dynamic>> deleteRequest(String endpoint) async {
    return {
      'endpoint': endpoint,
      'success': true,
    };
  }
}
