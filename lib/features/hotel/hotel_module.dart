// ============================================================
//  hotel_module.dart
//  Main entry point — import this single file in your app
//
//  Usage:
//    import 'hotel/hotel_module.dart';
//
//  Then navigate to:
//    Navigator.push(context, MaterialPageRoute(
//      builder: (_) => const HotelSearchScreen(),
//    ));
// ============================================================

// Models
export 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';

// Screens
export 'package:cognexiai_safar/features/hotel/screens/hotel_booking_confirmation_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/hotel_booking_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/hotel_detail_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/hotel_list_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/hotel_search_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/hotel_transaction_history_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/payment_success_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/payment_selection_screen.dart';
export 'package:cognexiai_safar/features/hotel/screens/review_booking_screen.dart';

// Services
export 'package:cognexiai_safar/features/hotel/services/hotel_api_client.dart';
export 'package:cognexiai_safar/features/hotel/services/hotel_payment_service.dart';

// Widgets
export 'package:cognexiai_safar/features/hotel/widgets/hotel_amenity_chip.dart';
export 'package:cognexiai_safar/features/hotel/widgets/hotel_card_widget.dart';
export 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
export 'package:cognexiai_safar/features/hotel/widgets/hotel_filter_widget.dart';
