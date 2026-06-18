class TrainSearchQuery {
  final String fromStation;
  final String toStation;
  final DateTime travelDate;
  final String travelClass;
  final bool directOnly;

  TrainSearchQuery({
    required this.fromStation,
    required this.toStation,
    required this.travelDate,
    required this.travelClass,
    required this.directOnly,
  });

  TrainSearchQuery copyWith({
    String? fromStation,
    String? toStation,
    DateTime? travelDate,
    String? travelClass,
    bool? directOnly,
  }) {
    return TrainSearchQuery(
      fromStation: fromStation ?? this.fromStation,
      toStation: toStation ?? this.toStation,
      travelDate: travelDate ?? this.travelDate,
      travelClass: travelClass ?? this.travelClass,
      directOnly: directOnly ?? this.directOnly,
    );
  }
}