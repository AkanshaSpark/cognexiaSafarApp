import 'package:cognexiai_safar/features/train/models/train_search_query.dart';

class TrainSearchState {
  const TrainSearchState({
    required this.travelDate,
    required this.selectedClass,
    this.directOnly = false,
  });

  final DateTime travelDate;
  final String selectedClass;
  final bool directOnly;

  factory TrainSearchState.initial() => TrainSearchState(
        travelDate: DateTime.now(),
        selectedClass: 'ALL',
      );

  TrainSearchState copyWith({
    DateTime? travelDate,
    String? selectedClass,
    bool? directOnly,
  }) =>
      TrainSearchState(
        travelDate: travelDate ?? this.travelDate,
        selectedClass: selectedClass ?? this.selectedClass,
        directOnly: directOnly ?? this.directOnly,
      );

  TrainSearchQuery toQuery({
    required String fromStation,
    required String toStation,
  }) =>
      TrainSearchQuery(
        fromStation: fromStation,
        toStation: toStation,
        travelDate: travelDate,
        travelClass: selectedClass,
        directOnly: directOnly,
      );
}