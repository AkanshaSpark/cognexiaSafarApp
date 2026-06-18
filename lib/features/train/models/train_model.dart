import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';

/// Lightweight class used for filtering/sorting in results screen
class TrainClass {
  const TrainClass({required this.code, this.fare});
  final String code;
  final double? fare;
}

class TrainModel {
  const TrainModel({
    required this.number,
    required this.name,
    required this.type,
    required this.fromStation,
    required this.toStation,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.direct,
    required this.boardingStations,
    required this.fareOptions,
    this.runsDays = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
  });

  final String number;
  final String name;
  final String type;
  final String fromStation;
  final String toStation;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final bool direct;
  final List<String>
      boardingStations; // plain strings — no BoardingStation class
  final List<TrainFareOption> fareOptions; // single unified type
  final List<String> runsDays;

  /// Derived — used by results screen for filter/sort
  List<TrainClass> get classes => fareOptions
      .map((f) => TrainClass(code: f.classCode, fare: f.baseFare))
      .toList();

  /// Returns the fare matching [classCode], or the first fare as fallback
  TrainFareOption preferredFare(String classCode) {
    return fareOptions.firstWhere(
      (f) => f.classCode == classCode,
      orElse: () => fareOptions.first,
    );
  }
}
