import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:cognexiai_safar/features/train/state/train_search_state.dart';
import 'package:cognexiai_safar/features/train/widgets/train_search_form.dart';
import 'package:cognexiai_safar/features/train/widgets/train_info_section.dart';
import 'package:cognexiai_safar/features/train/widgets/train_promo_banner.dart';
import 'package:cognexiai_safar/features/train/screens/train_booking_history_screen.dart';
import 'package:cognexiai_safar/features/train/screens/train_results_screen.dart';

// Faint orange page background — just a whisper of warmth
const _kPageBg = Color(0xFFFFF6F0);

class TrainSearchScreen extends StatefulWidget {
  const TrainSearchScreen({super.key});
  @override
  State<TrainSearchScreen> createState() => _TrainSearchScreenState();
}

class _TrainSearchScreenState extends State<TrainSearchScreen> {
  String _fromCode = 'NDLS';
  String _fromCity = 'New Delhi';
  String _toCode = 'BCT';
  String _toCity = 'Mumbai Central';
  TrainSearchState _state = TrainSearchState.initial();

  void _onFromChanged(String c, String city) => setState(() {
        _fromCode = c;
        _fromCity = city;
      });
  void _onToChanged(String c, String city) => setState(() {
        _toCode = c;
        _toCity = city;
      });
  void _onSwap() => setState(() {
        final tc = _fromCode;
        final tct = _fromCity;
        _fromCode = _toCode;
        _fromCity = _toCity;
        _toCode = tc;
        _toCity = tct;
      });
  void _onDateChanged(DateTime d) =>
      setState(() => _state = _state.copyWith(travelDate: d));
  void _onClassChanged(String c) =>
      setState(() => _state = _state.copyWith(selectedClass: c));

  void _handleSearch() {
    if (_fromCode.isEmpty || _toCode.isEmpty) {
      _msg('Enter source & destination');
      return;
    }
    if (_fromCode == _toCode) {
      _msg('Source & destination cannot be same');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TrainResultsScreen(
          query: _state.toQuery(fromStation: _fromCode, toStation: _toCode),
        ),
      ),
    );
  }

  void _openBookings() => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const TrainBookingHistoryScreen()));

  void _msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _handleInfoTap(String label) =>
      label == 'My Bookings' ? _openBookings() : _msg('$label coming soon');

  static const _popularRoutes = [
    ('Delhi to Mumbai', 'NDLS', 'New Delhi', 'BCT', 'Mumbai Central'),
    ('Delhi to Chennai', 'NDLS', 'New Delhi', 'MAS', 'Chennai Central'),
    ('Delhi to Bangalore', 'NDLS', 'New Delhi', 'BLR', 'Bengaluru City'),
    ('Mumbai to Kolkata', 'BCT', 'Mumbai Central', 'HWH', 'Howrah Junction'),
    ('Delhi to Hyderabad', 'NDLS', 'New Delhi', 'HYB', 'Hyderabad Deccan'),
    ('Delhi to Jaipur', 'NDLS', 'New Delhi', 'JP', 'Jaipur Junction'),
  ];

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    return Scaffold(
      // ── Faint orange page background ──────────────────────────────────────
      backgroundColor: _kPageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back, color: Color(0xFF1A1A2E), size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Trains',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded,
                color: Color(0xFF1A1A2E), size: 22),
            tooltip: 'Booking History',
            onPressed: _openBookings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Search form container ─────────────────────────────────────
            // The form itself has white bg + shadow, sits on the orange page bg
            TrainSearchForm(
              fromCode: _fromCode,
              fromCity: _fromCity,
              toCode: _toCode,
              toCity: _toCity,
              travelDate: _state.travelDate,
              selectedClass: _state.selectedClass,
              onFromChanged: _onFromChanged,
              onToChanged: _onToChanged,
              onSwap: _onSwap,
              onDateChanged: _onDateChanged,
              onClassChanged: _onClassChanged,
              onSearch: _handleSearch,
            ),

            // ── Promo banner container ────────────────────────────────────
            const SizedBox(height: 12),
            const PromoBanner(),

            // ── Info / quick actions container ────────────────────────────
            const SizedBox(height: 12),
            _SectionCard(
              child: TrainInfoSection(onTap: _handleInfoTap),
            ),

            // ── Popular Routes container ──────────────────────────────────
            const SizedBox(height: 12),
            _SectionCard(
              child: _PopularRoutesSection(
                routes: _popularRoutes,
                onRouteTap: (fromCode, fromCity, toCode, toCity) {
                  setState(() {
                    _fromCode = fromCode;
                    _fromCity = fromCity;
                    _toCode = toCode;
                    _toCity = toCity;
                  });
                  Scrollable.ensureVisible(context);
                },
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── Reusable white card that wraps each section ───────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE0CC), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0AFF8C42),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ── Popular Routes Section ────────────────────────────────────────────────────
class _PopularRoutesSection extends StatelessWidget {
  const _PopularRoutesSection({
    required this.routes,
    required this.onRouteTap,
  });

  final List<(String, String, String, String, String)> routes;
  final void Function(String, String, String, String) onRouteTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Routes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: routes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.8,
          ),
          itemBuilder: (_, i) {
            final r = routes[i];
            return _RouteChip(
              label: r.$1,
              onTap: () => onRouteTap(r.$2, r.$3, r.$4, r.$5),
            );
          },
        ),
      ],
    );
  }
}

class _RouteChip extends StatelessWidget {
  const _RouteChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // Very faint orange tint on the chips so they feel warm
          color: const Color(0xFFFFF6F0),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFFD9BF)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A1A2E),
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}