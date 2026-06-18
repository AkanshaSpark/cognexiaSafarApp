import 'dart:math';

import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';
import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';
import 'package:cognexiai_safar/features/train/models/train_search_query.dart';

// TODO: Connect real API later

class TrainBookingService {
  TrainBookingService._();
  static final TrainBookingService instance = TrainBookingService._();

  final List<TrainBookingModel> _bookings = [];

  List<TrainBookingModel> get bookings => List.unmodifiable(_bookings);

  TrainBookingModel createBooking({
    required TrainModel train,
    required TrainFareOption selectedFare,
    required String boardingStation,
    required TrainSearchQuery query,
    required List<TravellerInfo> travellers,
  }) {
    final booking = TrainBookingModel(
      bookingId: _generateBookingId(),
      pnr: _generatePNR(),
      train: train,
      selectedFare: selectedFare,
      boardingStation: boardingStation,
      query: query,
      travellers: travellers,
      bookingDate: DateTime.now(),
      status: selectedFare.seatsLeft > 0 ? 'CONFIRMED' : 'WAITLIST',
      totalAmount: selectedFare.totalFare * travellers.length,
    );
    _bookings.insert(0, booking);
    return booking;
  }

  // Alias used by train_booking_screen.dart
  void saveBooking(TrainBookingModel booking) {
    _bookings.insert(0, booking);
  }

  String _generateBookingId() {
    final rand = Random();
    return 'BK${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}'
        '${rand.nextInt(99).toString().padLeft(2, '0')}';
  }

  String _generatePNR() {
    final rand = Random();
    return List.generate(10, (_) => rand.nextInt(10)).join();
  }
}