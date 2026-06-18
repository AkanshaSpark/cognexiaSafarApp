import 'package:cognexiai_safar/features/train/models/train_refund_plan.dart';
import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';

class TrainBookingPricing {
  const TrainBookingPricing({
    required this.travellerCount,
    required this.baseFare,
    required this.cateringCharge,
    required this.reservationCharge,
    required this.superfastCharge,
    required this.tax,
    required this.refundCharge,
    required this.couponDiscount,
    required this.totalPerTraveller,
    required this.totalPayable,
  });

  final int travellerCount;
  final double baseFare;
  final double cateringCharge;
  final double reservationCharge;
  final double superfastCharge;
  final double tax;
  final double refundCharge;
  final double couponDiscount;
  final double totalPerTraveller;
  final double totalPayable;

  factory TrainBookingPricing.fromSelection({
    required TrainFareOption fare,
    required TrainRefundPlan refundPlan,
    required int travellerCount,
    required bool couponEnabled,
    required String couponCode,
  }) {
    final safeTravellerCount = travellerCount == 0 ? 1 : travellerCount;
    final tax = fare.tax;
    final refundCharge = refundPlan.chargePerTraveller;
    final totalPerTraveller = fare.baseFare +
        fare.cateringCharge +
        fare.reservationCharge +
        fare.superfastCharge +
        tax +
        refundCharge;
    final rawTotal = totalPerTraveller * safeTravellerCount;
    final couponDiscount =
        couponEnabled && couponCode.trim().toUpperCase() == 'TRAIN50'
            ? 50.0
            : 0.0;
    final totalPayable =
        rawTotal - couponDiscount < 0 ? 0.0 : rawTotal - couponDiscount;

    return TrainBookingPricing(
      travellerCount: safeTravellerCount,
      baseFare: fare.baseFare,
      cateringCharge: fare.cateringCharge,
      reservationCharge: fare.reservationCharge,
      superfastCharge: fare.superfastCharge,
      tax: tax,
      refundCharge: refundCharge,
      couponDiscount: couponDiscount,
      totalPerTraveller: totalPerTraveller,
      totalPayable: totalPayable,
    );
  }
}
