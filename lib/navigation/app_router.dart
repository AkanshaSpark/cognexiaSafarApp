import 'package:flutter/material.dart';

// 🔹 Splash & Onboarding
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/onboarding_screen.dart';

// 🔹 Auth Screens
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/password_login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/welcome_screen.dart';

// 🔹 Home & Other Screens
import '../features/home/screens/my_bookings_screen.dart';
import '../features/home/screens/notifications_screen.dart';
import '../features/flight/screens/flights_screen.dart';
import '../features/flight/screens/flight_seat_selection_screen.dart';
import '../features/flight/screens/flight_meal_selection_screen.dart';
import '../features/flight/screens/flight_baggage_selection_screen.dart';
import '../features/flight/screens/flight_addons_summary_screen.dart';
import '../features/bus/screens/bus_search_screen.dart';
import '../features/bus/screens/bus_list_screen.dart';
import 'main_screen.dart';

class AppRouter {
  const AppRouter._();

  // 🔥 ROUTES
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String passwordLogin = '/password-login';
  static const String home = '/home';
  static const String myBookings = '/my-bookings';
  static const String flights = '/flights';
  static const String flightSeatSelection = '/flight-seat-selection';
  static const String flightMealSelection = '/flight-meal-selection';
  static const String flightBaggageSelection = '/flight-baggage-selection';
  static const String flightAddonsSummary = '/flight-addons-summary';
  static const String busSearch = '/bus-search';
  static const String busList = '/bus-list';
  static const String notifications = '/notifications';

  // 🔥 ROUTER FUNCTION
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = (settings.arguments as Map?)?.cast<String, dynamic>() ?? {};

    switch (settings.name) {
      // ✅ Splash
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      // ✅ Onboarding
      case onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
          settings: settings,
        );

      // ✅ Welcome
      case welcome:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
          settings: settings,
        );

      // ✅ Login
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      // ✅ OTP
      case otp:
        final contact = (args['mobile'] ?? args['email'] ?? '').toString();
        return MaterialPageRoute(
          builder: (_) => OtpScreen(mobile: contact),
          settings: settings,
        );

      // ✅ Register
      case register:
        return MaterialPageRoute(
          builder: (_) => RegisterScreen(
            prefillEmail: args['prefillEmail']?.toString(),
            prefillMobile: args['prefillMobile']?.toString(),
          ),
          settings: settings,
        );

      // ✅ Forgot Password
      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => ForgotPasswordScreen(
            prefillEmail:
                (args['email'] ?? args['prefillEmail'] ?? '').toString(),
          ),
          settings: settings,
        );

      // ✅ Password Login
      case passwordLogin:
        return MaterialPageRoute(
          builder: (_) => PasswordLoginScreen(
            email: (args['email'] ?? '').toString(),
          ),
          settings: settings,
        );

      // ✅ Home
      case home:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
          settings: settings,
        );

      case myBookings:
        return MaterialPageRoute(
          builder: (_) => const MyBookingsScreen(),
          settings: settings,
        );

      case flights:
        return MaterialPageRoute(
          builder: (_) => const FlightsScreen(),
          settings: settings,
        );

      case flightSeatSelection:
        return MaterialPageRoute(
          builder: (_) => const FlightSeatSelectionScreen(),
          settings: settings,
        );

      case flightMealSelection:
        return MaterialPageRoute(
          builder: (_) => const FlightMealSelectionScreen(),
          settings: settings,
        );

      case flightBaggageSelection:
        return MaterialPageRoute(
          builder: (_) => const FlightBaggageSelectionScreen(),
          settings: settings,
        );

      case flightAddonsSummary:
        return MaterialPageRoute(
          builder: (_) => const FlightAddonsSummaryScreen(),
          settings: settings,
        );

      case busSearch:
        return MaterialPageRoute(
          builder: (_) => const BusSearchScreen(),
          settings: settings,
        );

      case busList:
        return MaterialPageRoute(
          builder: (_) => const BusListScreen(),
          settings: settings,
        );

      case notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      // 🔥 Default fallback
      default:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
    }
  }
}
