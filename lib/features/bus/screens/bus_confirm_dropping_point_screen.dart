import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'bus_booking_draft.dart';
import 'bus_confirm_boarding_point_screen.dart';
import 'bus_phase3_flow_state.dart';
import 'bus_traveller_details_screen.dart';

class BusConfirmDroppingPointScreen extends StatefulWidget {
  final BusPhase3FlowState flowState;

  const BusConfirmDroppingPointScreen({super.key, required this.flowState});

  @override
  State<BusConfirmDroppingPointScreen> createState() =>
      _BusConfirmDroppingPointScreenState();
}

class _BusConfirmDroppingPointScreenState
    extends State<BusConfirmDroppingPointScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  String? _selectedId;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.flowState.selectedDroppingId;
  }

  Future<void> _showProcessingModal() async {
    final finalFlowState = widget.flowState.copyWith(
      selectedDroppingId: _selectedId,
    );
    setState(() => _isProcessing = true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _BlockingProcessingModal(),
    );
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    setState(() => _isProcessing = false);

    final draft = BusBookingDraft.fromPhase3State(finalFlowState);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusTravellerDetailsScreen(draft: draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.flowState.droppingPoints;
    final canProceed = _selectedId != null && !_isProcessing;

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text(
          'Confirm Dropping Point',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: _cardBg,
            padding: const EdgeInsets.all(16),
            child: _topTabs(activeBoarding: false),
          ),
          const Divider(height: 1, color: _divider),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: points.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final point = points[index];
                final id = point['id'] ?? '';
                final selected = _selectedId == id;
                return InkWell(
                  onTap: () => setState(() => _selectedId = id),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppTheme.primaryColor : _divider,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                point['name'] ?? '',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                point['address'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          point['time'] ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: _cardBg,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: canProceed ? _showProcessingModal : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'PROCEED',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topTabs({required bool activeBoarding}) {
    Widget tab({
      required String label,
      required bool active,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: active ? AppTheme.primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active ? AppTheme.primaryColor : _divider,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tab(
          label: 'Boarding',
          active: activeBoarding,
          onTap: () {
            final next = widget.flowState.copyWith(
              selectedDroppingId: _selectedId,
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    BusConfirmBoardingPointScreen(flowState: next),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        tab(label: 'Dropping', active: !activeBoarding, onTap: () {}),
      ],
    );
  }
}

class _BlockingProcessingModal extends StatelessWidget {
  const _BlockingProcessingModal();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.8),
              ),
              SizedBox(height: 12),
              Text(
                'Just a moment...',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
