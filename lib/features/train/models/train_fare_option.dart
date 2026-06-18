class TrainFareOption {
  const TrainFareOption({
    required this.classCode,
    required this.baseFare,
    required this.seatsLeft,
    required this.status,
    this.cateringCharge = 0,
    this.reservationCharge = 0,
    this.superfastCharge = 0,
    this.tax = 0,
  });

  final String classCode;
  final double baseFare;
  final int seatsLeft;
  final String status;
  final double cateringCharge;
  final double reservationCharge;
  final double superfastCharge;
  final double tax;

  double get totalFare =>
      baseFare + cateringCharge + reservationCharge + superfastCharge + tax;
}
