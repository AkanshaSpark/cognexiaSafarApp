import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'flight_passenger_details_screen.dart';

class FlightAddonsSummaryScreen extends StatelessWidget {
  const FlightAddonsSummaryScreen({super.key});

  Map<String, dynamic> _routeArgs(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      return args;
    }
    return const <String, dynamic>{};
  }

  String _readString(
    Map<String, dynamic> args,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = args[key]?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return fallback;
  }

  int _readAmount(
    Map<String, dynamic> args,
    List<String> keys, {
    int fallback = 0,
  }) {
    for (final key in keys) {
      final value = args[key];
      if (value is int) {
        return value;
      }
      if (value is num) {
        return value.toInt();
      }
      if (value is String) {
        final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
        final parsed = int.tryParse(digits);
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return fallback;
  }

  String _formatAmount(int amount) {
    if (amount <= 0) {
      return '\u20B90';
    }

    final value = amount.toString();
    if (value.length <= 3) {
      return '\u20B9$value';
    }

    final lastThree = value.substring(value.length - 3);
    String leading = value.substring(0, value.length - 3);
    final parts = <String>[];

    while (leading.length > 2) {
      parts.insert(0, leading.substring(leading.length - 2));
      leading = leading.substring(0, leading.length - 2);
    }

    if (leading.isNotEmpty) {
      parts.insert(0, leading);
    }

    return '\u20B9${parts.join(',')},$lastThree';
  }

  String _addonLabel(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      return 'Not selected';
    }
    return value;
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE9F8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: FlightBrandColors.iconBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: FlightBrandColors.primaryBlue, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.blueGrey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: emphasize ? 16 : 13,
              fontWeight: FontWeight.w800,
              color: emphasize ? FlightBrandColors.primaryBlue : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _onContinue({
    required BuildContext context,
    required String airline,
    required String flightCode,
    required String from,
    required String to,
    required String departTime,
    required String arriveTime,
    required String duration,
    required String date,
    required String travellerClass,
    required String seat,
    required String meal,
    required String baggage,
    required int addonsTotal,
    required int finalTotal,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: RouteSettings(
          arguments: <String, dynamic>{
            'seat': seat,
            'meal': meal,
            'baggage': baggage,
            'addonsTotal': addonsTotal,
          },
        ),
        builder:
            (_) => PassengerDetailsScreen(
              airline: airline,
              flightCode: flightCode,
              from: from,
              to: to,
              departTime: departTime,
              arriveTime: arriveTime,
              duration: duration,
              date: date,
              totalAmount: _formatAmount(finalTotal),
              bookingType: 'flight',
              travellerClass: travellerClass,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = _routeArgs(context);

    final from = _readString(args, const ['from'], 'DEL');
    final to = _readString(args, const ['to'], 'BOM');
    final airline = _readString(args, const ['airline'], 'IndiGo');
    final flightCode = _readString(args, const [
      'flightCode',
      'flightNumber',
    ], '6E 123');
    final date = _readString(args, const ['date'], '15 Apr 2026');
    final departTime = _readString(args, const ['departTime'], '06:30');
    final arriveTime = _readString(args, const ['arriveTime'], '08:45');
    final duration = _readString(args, const ['duration'], '2h 15m');
    final travellerClass = _readString(args, const [
      'travellerClass',
    ], 'Economy');

    final seat = _addonLabel(
      _readString(args, const ['seat', 'selectedSeat'], 'Not selected'),
    );
    final meal = _addonLabel(_readString(args, const ['meal'], 'Not selected'));
    final baggage = _addonLabel(
      _readString(args, const ['baggage'], 'Not selected'),
    );

    final seatPrice = _readAmount(args, const [
      'seatPrice',
      'selectedSeatPrice',
    ], fallback: 0);
    final mealPrice = _readAmount(args, const ['mealPrice'], fallback: 0);
    final baggagePrice = _readAmount(args, const ['baggagePrice'], fallback: 0);
    final addonsTotal = seatPrice + mealPrice + baggagePrice;

    final baseFare = _readAmount(args, const [
      'baseAmount',
      'baseFare',
    ], fallback: 0);
    final finalTotal = baseFare + addonsTotal;

    final totalLabel =
        baseFare > 0 ? _formatAmount(finalTotal) : _formatAmount(addonsTotal);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FF),
      appBar: AppBar(
        title: const Text('Review Add-ons'),
        backgroundColor: FlightBrandColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFDDEAF8))),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      totalLabel,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: FlightBrandColors.primaryBlue,
                      ),
                    ),
                    Text(
                      baseFare > 0 ? 'Base fare + add-ons' : 'Total add-ons',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      () => _onContinue(
                        context: context,
                        airline: airline,
                        flightCode: flightCode,
                        from: from,
                        to: to,
                        departTime: departTime,
                        arriveTime: arriveTime,
                        duration: duration,
                        date: date,
                        travellerClass: travellerClass,
                        seat: seat,
                        meal: meal,
                        baggage: baggage,
                        addonsTotal: addonsTotal,
                        finalTotal: finalTotal,
                      ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FlightBrandColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          children: [
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    Icons.flight_takeoff_rounded,
                    'Journey Summary',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$from -> $to',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$airline  $flightCode',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.blueGrey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$date  |  $departTime - $arriveTime',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$duration  |  $travellerClass',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(Icons.fact_check_rounded, 'Selected Add-ons'),
                  const SizedBox(height: 12),
                  _summaryRow('Seat', seat),
                  _summaryRow('Meal', meal),
                  _summaryRow('Baggage', baggage),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(Icons.receipt_long_rounded, 'Price Breakdown'),
                  const SizedBox(height: 12),
                  _summaryRow('Seat price', _formatAmount(seatPrice)),
                  _summaryRow('Meal price', _formatAmount(mealPrice)),
                  _summaryRow('Baggage price', _formatAmount(baggagePrice)),
                  const Divider(height: 20, color: Color(0xFFDCE9F8)),
                  _summaryRow(
                    'Total Add-ons price',
                    _formatAmount(addonsTotal),
                    emphasize: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
