enum FlightTripType { oneWay, roundTrip, multiCity }

class TravellerInfo {
  final int adults;
  final int children;
  final int infants;
  final String cabinLabel;
  final int cabinClass;

  const TravellerInfo({
    required this.adults,
    required this.children,
    required this.infants,
    required this.cabinLabel,
    required this.cabinClass,
  });

  int get total => adults + children + infants;

  String get summary => '$total Traveller${total > 1 ? 's' : ''} | $cabinLabel';

  TravellerInfo copyWith({
    int? adults,
    int? children,
    int? infants,
    String? cabinLabel,
    int? cabinClass,
  }) {
    return TravellerInfo(
      adults: adults ?? this.adults,
      children: children ?? this.children,
      infants: infants ?? this.infants,
      cabinLabel: cabinLabel ?? this.cabinLabel,
      cabinClass: cabinClass ?? this.cabinClass,
    );
  }
}

class FlightSearchParams {
  final FlightTripType tripType;
  final String selectedFilter;
  final TravellerInfo travellerInfo;
  final String from;
  final String to;
  final String departureDate;
  final String returnDate;
  final List<String> multiFrom;
  final List<String> multiTo;
  final List<String> multiDate;

  const FlightSearchParams({
    required this.tripType,
    required this.selectedFilter,
    required this.travellerInfo,
    required this.from,
    required this.to,
    required this.departureDate,
    required this.returnDate,
    required this.multiFrom,
    required this.multiTo,
    required this.multiDate,
  });

  bool get isMultiCity => tripType == FlightTripType.multiCity;

  String get effectiveOrigin =>
      isMultiCity && multiFrom.isNotEmpty ? multiFrom.first : from;

  String get effectiveDestination =>
      isMultiCity && multiTo.isNotEmpty ? multiTo.first : to;

  String get effectiveDepartureDate =>
      isMultiCity && multiDate.isNotEmpty ? multiDate.first : departureDate;

  int get journeyType =>
      tripType == FlightTripType.oneWay
          ? 1
          : tripType == FlightTripType.roundTrip
          ? 2
          : 3;
}
