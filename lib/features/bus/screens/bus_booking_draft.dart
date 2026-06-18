import 'bus_phase3_flow_state.dart';

class BusTravellerDraft {
  final String seatId;
  final String title;
  final String fullName;
  final String age;

  const BusTravellerDraft({
    required this.seatId,
    this.title = 'Mr',
    this.fullName = '',
    this.age = '',
  });

  BusTravellerDraft copyWith({
    String? seatId,
    String? title,
    String? fullName,
    String? age,
  }) {
    return BusTravellerDraft(
      seatId: seatId ?? this.seatId,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
    );
  }
}

class BusBookingDraft {
  final String origin;
  final String destination;
  final String journeyDate;
  final String busName;
  final String busType;
  final int pricePerSeat;
  final List<String> selectedSeats;
  final Map<String, String> boardingPoint;
  final Map<String, String> droppingPoint;
  final List<BusTravellerDraft> travellers;
  final String contactEmail;
  final String contactMobile;
  final String countryCode;
  final bool promoEnabled;
  final String promoCode;
  final bool promoApplied;
  final bool isGuestFlow;
  final String selectedPaymentMethod;

  const BusBookingDraft({
    required this.origin,
    required this.destination,
    required this.journeyDate,
    required this.busName,
    required this.busType,
    required this.pricePerSeat,
    required this.selectedSeats,
    required this.boardingPoint,
    required this.droppingPoint,
    required this.travellers,
    this.contactEmail = '',
    this.contactMobile = '',
    this.countryCode = '+91',
    this.promoEnabled = false,
    this.promoCode = '',
    this.promoApplied = false,
    this.isGuestFlow = true,
    this.selectedPaymentMethod = '',
  });

  int get seatCount => selectedSeats.length;

  int get _safeSeatCount => seatCount <= 0 ? 1 : seatCount;
  int get _safePricePerSeat => pricePerSeat <= 0 ? 1 : pricePerSeat;

  int get basicFare => _safePricePerSeat * _safeSeatCount;

  int get taxesAndFees => (basicFare * 0.08).round().clamp(0, 99999999);

  int get savings => promoApplied ? (_safeSeatCount * 50) : 0;

  int get netPayable => (basicFare + taxesAndFees - savings).clamp(0, 99999999);

  BusBookingDraft copyWith({
    String? origin,
    String? destination,
    String? journeyDate,
    String? busName,
    String? busType,
    int? pricePerSeat,
    List<String>? selectedSeats,
    Map<String, String>? boardingPoint,
    Map<String, String>? droppingPoint,
    List<BusTravellerDraft>? travellers,
    String? contactEmail,
    String? contactMobile,
    String? countryCode,
    bool? promoEnabled,
    String? promoCode,
    bool? promoApplied,
    bool? isGuestFlow,
    String? selectedPaymentMethod,
  }) {
    return BusBookingDraft(
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      journeyDate: journeyDate ?? this.journeyDate,
      busName: busName ?? this.busName,
      busType: busType ?? this.busType,
      pricePerSeat: pricePerSeat ?? this.pricePerSeat,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      boardingPoint: boardingPoint ?? this.boardingPoint,
      droppingPoint: droppingPoint ?? this.droppingPoint,
      travellers: travellers ?? this.travellers,
      contactEmail: contactEmail ?? this.contactEmail,
      contactMobile: contactMobile ?? this.contactMobile,
      countryCode: countryCode ?? this.countryCode,
      promoEnabled: promoEnabled ?? this.promoEnabled,
      promoCode: promoCode ?? this.promoCode,
      promoApplied: promoApplied ?? this.promoApplied,
      isGuestFlow: isGuestFlow ?? this.isGuestFlow,
      selectedPaymentMethod: selectedPaymentMethod ?? this.selectedPaymentMethod,
    );
  }

  static BusBookingDraft fromPhase3State(BusPhase3FlowState state) {
    final seats = state.selectedSeatIds.toList()..sort();
    final boarding = state.boardingPoints.firstWhere(
      (p) => p['id'] == state.selectedBoardingId,
      orElse: () => state.boardingPoints.isNotEmpty
          ? state.boardingPoints.first
          : <String, String>{
              'id': '',
              'name': 'Boarding Point',
              'address': '',
              'time': '',
            },
    );
    final dropping = state.droppingPoints.firstWhere(
      (p) => p['id'] == state.selectedDroppingId,
      orElse: () => state.droppingPoints.isNotEmpty
          ? state.droppingPoints.first
          : <String, String>{
              'id': '',
              'name': 'Dropping Point',
              'address': '',
              'time': '',
            },
    );

    // TODO(backend): Confirm exact passenger and contact payload keys with booking API.
    final safeSeats = seats.isEmpty ? <String>['S-1'] : seats;
    return BusBookingDraft(
      origin: state.origin,
      destination: state.destination,
      journeyDate: state.journeyDate,
      busName: state.busName,
      busType: state.busType,
      pricePerSeat: state.pricePerSeat <= 0 ? 1 : state.pricePerSeat,
      selectedSeats: safeSeats,
      boardingPoint: Map<String, String>.from(boarding),
      droppingPoint: Map<String, String>.from(dropping),
      travellers: safeSeats
          .map((seat) => BusTravellerDraft(seatId: seat))
          .toList(),
    );
  }
}

String busSeatLabel(String seatId) {
  if (!seatId.contains('-')) return seatId;
  final parts = seatId.split('-');
  if (parts.length != 2) return seatId;
  final prefix = parts[0] == 'U'
      ? 'U'
      : parts[0] == 'L'
          ? 'L'
          : '';
  return '$prefix${parts[1]}';
}
