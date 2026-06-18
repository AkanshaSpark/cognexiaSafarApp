import 'package:flutter/foundation.dart';

class HolidayAppProvider extends ChangeNotifier {
  // App state variables
  String? _userLocation;
  String? _destination;
  double? _fare;

  // Getters
  String? get userLocation => _userLocation;
  String? get destination => _destination;
  double? get fare => _fare;

  // Setters
  void setUserLocation(String location) {
    _userLocation = location;
    notifyListeners();
  }

  void setDestination(String destination) {
    _destination = destination;
    notifyListeners();
  }

  void setFare(double fare) {
    _fare = fare;
    notifyListeners();
  }

  void resetBooking() {
    _userLocation = null;
    _destination = null;
    _fare = null;
    notifyListeners();
  }
}
