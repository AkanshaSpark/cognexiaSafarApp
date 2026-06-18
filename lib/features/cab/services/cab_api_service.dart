class CabApiService {
  // TODO: Connect real API later
  static const List<Map<String, dynamic>> _dummyCabs = [
    {
      'id': 'cab-001',
      'name': 'WagonR',
      'type': 'Hatchback',
      'fare': 899,
      'image': 'assets/cab/images/cabimage/wagnor.jpg',
    },
    {
      'id': 'cab-002',
      'name': 'Innova',
      'type': 'SUV',
      'fare': 1599,
      'image': 'assets/cab/images/cabimage/inovo.jpg',
    },
    {
      'id': 'cab-003',
      'name': 'XUV',
      'type': 'Premium SUV',
      'fare': 1899,
      'image': 'assets/cab/images/cabimage/xuv.jpg',
    },
  ];

  static Future<Map<String, dynamic>> getRequest(String endpoint) async {
    return {
      'endpoint': endpoint,
      'data': _dummyCabs,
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
