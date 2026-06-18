import 'package:cognexiai_safar/features/train/models/train_refund_plan.dart';
import 'package:cognexiai_safar/features/train/models/train_traveller.dart';

class TrainBookingState {
  const TrainBookingState({
    required this.boardingStation,
    required this.selectedClass,
    required this.refundPlan,
    required this.travellers,
    required this.maxTravellers,
    required this.travellerErrors,
    required this.irctcUsername,
    required this.irctcPassword,
    required this.email,
    required this.mobile,
    required this.contactErrors,
    required this.couponEnabled,
    required this.couponCode,
    required this.couponMessage,
    required this.couponApplied,
    required this.selectedState,
    required this.saveBillingDetails,
    required this.acceptTerms,
    required this.formError,
    required this.isSubmitting,
  });

  factory TrainBookingState.initial({
    required String boardingStation,
    required String selectedClass,
  }) {
    return TrainBookingState(
      boardingStation: boardingStation,
      selectedClass: selectedClass,
      refundPlan: TrainRefundPlan.flex,
      travellers: const [],
      maxTravellers: 6,
      travellerErrors: const {},
      irctcUsername: '',
      irctcPassword: '',
      email: '',
      mobile: '',
      contactErrors: const {},
      couponEnabled: false,
      couponCode: '',
      couponMessage: '',
      couponApplied: false,
      selectedState: 'Delhi',
      saveBillingDetails: false,
      acceptTerms: false,
      formError: '',
      isSubmitting: false,
    );
  }

  final String boardingStation;
  final String selectedClass;
  final TrainRefundPlan refundPlan;
  final List<TrainTraveller> travellers;
  final int maxTravellers;
  final Map<int, String> travellerErrors;
  final String irctcUsername;
  final String irctcPassword;
  final String email;
  final String mobile;
  final Map<String, String> contactErrors;
  final bool couponEnabled;
  final String couponCode;
  final String couponMessage;
  final bool couponApplied;
  final String selectedState;
  final bool saveBillingDetails;
  final bool acceptTerms;
  final String formError;
  final bool isSubmitting;

  TrainBookingState copyWith({
    String? boardingStation,
    String? selectedClass,
    TrainRefundPlan? refundPlan,
    List<TrainTraveller>? travellers,
    int? maxTravellers,
    Map<int, String>? travellerErrors,
    String? irctcUsername,
    String? irctcPassword,
    String? email,
    String? mobile,
    Map<String, String>? contactErrors,
    bool? couponEnabled,
    String? couponCode,
    String? couponMessage,
    bool? couponApplied,
    String? selectedState,
    bool? saveBillingDetails,
    bool? acceptTerms,
    String? formError,
    bool clearFormError = false,
    bool? isSubmitting,
  }) {
    return TrainBookingState(
      boardingStation: boardingStation ?? this.boardingStation,
      selectedClass: selectedClass ?? this.selectedClass,
      refundPlan: refundPlan ?? this.refundPlan,
      travellers: travellers ?? this.travellers,
      maxTravellers: maxTravellers ?? this.maxTravellers,
      travellerErrors: travellerErrors ?? this.travellerErrors,
      irctcUsername: irctcUsername ?? this.irctcUsername,
      irctcPassword: irctcPassword ?? this.irctcPassword,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      contactErrors: contactErrors ?? this.contactErrors,
      couponEnabled: couponEnabled ?? this.couponEnabled,
      couponCode: couponCode ?? this.couponCode,
      couponMessage: couponMessage ?? this.couponMessage,
      couponApplied: couponApplied ?? this.couponApplied,
      selectedState: selectedState ?? this.selectedState,
      saveBillingDetails: saveBillingDetails ?? this.saveBillingDetails,
      acceptTerms: acceptTerms ?? this.acceptTerms,
      formError: clearFormError ? '' : formError ?? this.formError,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}