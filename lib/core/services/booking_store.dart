import 'package:flutter/foundation.dart';

class BookingStore {
  BookingStore._();

  static final ValueNotifier<List<Map<String, String>>> bookings =
      ValueNotifier<List<Map<String, String>>>([]);

  static void addBooking(Map<String, String> booking) {
    final current = List<Map<String, String>>.from(bookings.value);
    current.insert(0, booking);
    bookings.value = current;
  }
}
