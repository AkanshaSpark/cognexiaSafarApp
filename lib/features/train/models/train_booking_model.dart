import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';
import 'package:cognexiai_safar/features/train/models/train_search_query.dart';

class TravellerInfo {
  const TravellerInfo({
    required this.name,
    required this.age,
    required this.gender,
  });

  final String name;
  final int age;
  final String gender; // 'M', 'F', 'T'

  String get genderLabel {
    switch (gender) {
      case 'M':
        return 'Male';
      case 'F':
        return 'Female';
      default:
        return 'Other';
    }
  }
}

class TrainBookingModel {
  TrainBookingModel({
    required this.bookingId,
    required this.pnr,
    required this.train,
    required this.selectedFare,
    required this.boardingStation,
    required this.query,
    required this.travellers,
    required this.bookingDate,
    required this.status,
    required this.totalAmount,
  });

  final String bookingId;
  final String pnr;
  final TrainModel train;
  final TrainFareOption selectedFare;
  final String boardingStation;
  final TrainSearchQuery query;
  final List<TravellerInfo> travellers;
  final DateTime bookingDate;
  final String status; // 'CONFIRMED', 'WAITLIST'
  final double totalAmount;
}