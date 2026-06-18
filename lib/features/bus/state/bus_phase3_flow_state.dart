class BusPhase3FlowState {
  final String origin;
  final String destination;
  final String journeyDate;
  final int requiredSeats;
  final String busName;
  final String busType;
  final int pricePerSeat;
  final bool supportsDeck;
  final Set<String> selectedSeatIds;
  final String? selectedBoardingId;
  final String? selectedDroppingId;
  final List<Map<String, String>> boardingPoints;
  final List<Map<String, String>> droppingPoints;

  const BusPhase3FlowState({
    required this.origin,
    required this.destination,
    required this.journeyDate,
    required this.requiredSeats,
    required this.busName,
    required this.busType,
    required this.pricePerSeat,
    required this.supportsDeck,
    this.selectedSeatIds = const <String>{},
    this.selectedBoardingId,
    this.selectedDroppingId,
    this.boardingPoints = const <Map<String, String>>[],
    this.droppingPoints = const <Map<String, String>>[],
  });

  BusPhase3FlowState copyWith({
    String? origin,
    String? destination,
    String? journeyDate,
    int? requiredSeats,
    String? busName,
    String? busType,
    int? pricePerSeat,
    bool? supportsDeck,
    Set<String>? selectedSeatIds,
    String? selectedBoardingId,
    bool clearBoarding = false,
    String? selectedDroppingId,
    bool clearDropping = false,
    List<Map<String, String>>? boardingPoints,
    List<Map<String, String>>? droppingPoints,
  }) {
    return BusPhase3FlowState(
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      journeyDate: journeyDate ?? this.journeyDate,
      requiredSeats: requiredSeats ?? this.requiredSeats,
      busName: busName ?? this.busName,
      busType: busType ?? this.busType,
      pricePerSeat: pricePerSeat ?? this.pricePerSeat,
      supportsDeck: supportsDeck ?? this.supportsDeck,
      selectedSeatIds: selectedSeatIds ?? this.selectedSeatIds,
      selectedBoardingId: clearBoarding
          ? null
          : (selectedBoardingId ?? this.selectedBoardingId),
      selectedDroppingId: clearDropping
          ? null
          : (selectedDroppingId ?? this.selectedDroppingId),
      boardingPoints: boardingPoints ?? this.boardingPoints,
      droppingPoints: droppingPoints ?? this.droppingPoints,
    );
  }
}
