import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/holiday/screens/holiday_ticket_screen.dart';

class HolidayReviewRideDetailsScreen extends StatefulWidget {
  const HolidayReviewRideDetailsScreen({
    super.key,
    required this.pickupLocation,
    required this.carTitle,
    required this.tripDate,
    required this.tripTime,
    required this.packageHours,
    required this.packageKms,
    required this.estimatedFare,
  });

  final String pickupLocation;
  final String carTitle;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int packageHours;
  final int packageKms;
  final int estimatedFare;

  @override
  State<HolidayReviewRideDetailsScreen> createState() =>
      _ReviewRideDetailsScreenState();
}

enum _Gender { male, female, other }

enum _PayMode { part, full }

class _ReviewRideDetailsScreenState extends State<HolidayReviewRideDetailsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _usePickupAsBilling = true;
  _Gender? _selectedGender;
  _PayMode _selectedPayMode = _PayMode.part;
  int get _partPayAmount => 280;
  int get _fullPayAmount => widget.estimatedFare;

  void _showTapFeedback(String label) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label tapped'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _showPaymentInfo() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(18, 8, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Info',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Part Pay secures your booking with an advance amount. Full Pay settles the complete fare now.',
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                color: Color(0xFF444444),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _genderLabel() {
    switch (_selectedGender) {
      case _Gender.male:
        return 'Male';
      case _Gender.female:
        return 'Female';
      case _Gender.other:
        return 'Other';
      case null:
        return 'Not specified';
    }
  }

  String _generateTicketId() {
    final now = DateTime.now();
    final y = now.year.toString();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final serial =
        (now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');
    return 'CB-$y$m$d-$serial';
  }

  void _onPayNowTap() {
    final name = _nameController.text.trim();
    final mobile = _mobileController.text.trim();
    if (name.isEmpty || mobile.isEmpty) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please enter passenger name and mobile number'),
          ),
        );
      return;
    }

    final email = _emailController.text.trim().isEmpty
        ? 'Not provided'
        : _emailController.text.trim();
    final amountPaid =
        _selectedPayMode == _PayMode.part ? _partPayAmount : _fullPayAmount;
    final paymentMode =
        _selectedPayMode == _PayMode.part ? 'Part Pay' : 'Full Pay';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayTicketScreen(
          ticketId: _generateTicketId(),
          passengerName: name,
          mobile: mobile,
          email: email,
          gender: _genderLabel(),
          pickupLocation: widget.pickupLocation,
          billingLocation: _usePickupAsBilling
              ? widget.pickupLocation
              : 'Billing address not provided',
          carTitle: widget.carTitle,
          packageHours: widget.packageHours,
          packageKms: widget.packageKms,
          tripDate: widget.tripDate,
          tripTime: widget.tripTime,
          paymentMode: paymentMode,
          amountPaid: amountPaid,
          totalFare: _fullPayAmount,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111111),
        elevation: 0.7,
        titleSpacing: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 34),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Review Your Ride',
          style: TextStyle(
            fontSize: 46 * 0.45,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomPayBar(),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                responsive.horizontalPadding,
                responsive.scaled(14),
                responsive.horizontalPadding,
                responsive.scaled(130),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCouponAndOffersSection(),
                  SizedBox(height: responsive.scaled(22)),
                  _buildTravellerDetailsSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCouponAndOffersSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coupon & Offers',
            style: TextStyle(
              fontSize: 49 * 0.45,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDDDDDD)),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => _showTapFeedback('Login benefits'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8EFD8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Color(0xFFE5BE63),
                          child: Icon(Icons.key, color: Colors.black, size: 24),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Login Now for more Benefits',
                            style: TextStyle(
                              fontSize: 38 * 0.45,
                              color: Color(0xFF111111),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward,
                            size: 36, color: Color(0xFF222222)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => _showTapFeedback('Apply coupon'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD6D6D6)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'ENTER A COUPON',
                            style: TextStyle(
                              color: Color(0xFF949494),
                              fontSize: 22 * 0.72,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        Text(
                          'Apply',
                          style: TextStyle(
                            color: Color(0xFFA3A3A3),
                            fontSize: 21 * 0.72,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _buildTravellerDetailsSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Traveller Details',
            style: TextStyle(
              fontSize: 49 * 0.45,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDDDDDD)),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCF8EA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pickup Location',
                        style: TextStyle(
                          fontSize: 20 * 0.72,
                          color: Color(0xFF707070),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.pickupLocation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 42 * 0.45,
                          color: Color(0xFF111111),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(color: Color(0xFFD7D7D7), height: 1),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text(
                      'Traveller',
                      style: TextStyle(
                        fontSize: 22 * 0.72,
                        color: Color(0xFF3E3E3E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _showTapFeedback('Traveller details save'),
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 22 * 0.72,
                            color: Color(0xFFC89200),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _styledField(
                  controller: _nameController,
                  hint: 'FULL NAME',
                ),
                const SizedBox(height: 10),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showTapFeedback('Country code selector'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: _inputBoxDecoration(),
                      child: Row(
                        children: [
                          const Text(
                            '+91',
                            style: TextStyle(
                              fontSize: 22 * 0.72,
                              color: Color(0xFF111111),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down,
                              color: Color(0xFF666666)),
                          Container(
                            width: 1,
                            height: 28,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            color: const Color(0xFFD7D7D7),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Enter mobile number',
                                hintStyle: TextStyle(
                                  color: Color(0xFFACACAC),
                                  fontSize: 22 * 0.72,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _styledField(
                  controller: _emailController,
                  hint: 'EMAIL ID',
                ),
                const SizedBox(height: 10),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'GENDER',
                    style: TextStyle(
                      color: Color(0xFF8A8A8A),
                      fontSize: 20 * 0.72,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _genderOption(_Gender.male, 'Male'),
                    _genderOption(_Gender.female, 'Female'),
                    _genderOption(_Gender.other, 'Other'),
                  ],
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Or',
                    style: TextStyle(
                      color: Color(0xFF232323),
                      fontSize: 22 * 0.72,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _showTapFeedback('Login existing account'),
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                    child: Row(
                      children: [
                        Icon(Icons.account_circle_outlined,
                            color: Color(0xFFC89200), size: 28),
                        SizedBox(width: 6),
                        Text(
                          'LOG INTO EXISTING ACCOUNT',
                          style: TextStyle(
                            color: Color(0xFFC89200),
                            fontSize: 20 * 0.72,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(color: Color(0xFFD7D7D7), height: 1),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => setState(
                    () => _usePickupAsBilling = !_usePickupAsBilling,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _usePickupAsBilling,
                        onChanged: (value) => setState(
                          () => _usePickupAsBilling = value ?? true,
                        ),
                        activeColor: const Color(0xFFC89200),
                        side: const BorderSide(color: Color(0xFFC9C9C9)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Use pickup location as billing address',
                          style: TextStyle(
                            color: Color(0xFF333333),
                            fontSize: 20 * 0.72,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _styledField({
    required TextEditingController controller,
    required String hint,
  }) =>
      Container(
        decoration: _inputBoxDecoration(),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF808080),
              fontSize: 22 * 0.72,
              fontWeight: FontWeight.w500,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
        ),
      );

  BoxDecoration _inputBoxDecoration() => BoxDecoration(
        color: const Color(0xFFFCF8EA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD6D6D6)),
      );

  Widget _genderOption(_Gender gender, String label) => Expanded(
        child: InkWell(
          onTap: () => setState(() => _selectedGender = gender),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _selectedGender == gender
                          ? const Color(0xFFC89200)
                          : const Color(0xFF8E8E8E),
                      width: 2.2,
                    ),
                  ),
                  child: _selectedGender == gender
                      ? Center(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFC89200),
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF111111),
                    fontSize: 22 * 0.72,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildBottomPayBar() {
    final partPay = _partPayAmount;
    final fullPay = _fullPayAmount;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFF8EFD8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: InkWell(
              onTap: _showPaymentInfo,
              borderRadius: BorderRadius.circular(8),
              child: const Text(
                'Pay Rs280 in advance to reserve and rest to driver.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF8B6500),
                  fontSize: 19 * 0.72,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFF3A3A3A),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 420;
                final payNowButton = Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _onPayNowTap,
                    borderRadius: BorderRadius.circular(14),
                    child: Ink(
                      height: 64,
                      width: isCompact ? double.infinity : 156,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDBA92C), Color(0xFFC89200)],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'PAY NOW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 44 * 0.45,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                );

                final payOptions = Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _payOption(
                      title: 'Part Pay',
                      amount: 'Rs$partPay',
                      selected: _selectedPayMode == _PayMode.part,
                      onTap: () =>
                          setState(() => _selectedPayMode = _PayMode.part),
                    ),
                    _payOption(
                      title: 'Full Pay',
                      amount: 'Rs$fullPay',
                      selected: _selectedPayMode == _PayMode.full,
                      onTap: () =>
                          setState(() => _selectedPayMode = _PayMode.full),
                    ),
                    InkWell(
                      onTap: _showPaymentInfo,
                      borderRadius: BorderRadius.circular(16),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(Icons.info_outline,
                            color: Colors.white, size: 30),
                      ),
                    ),
                  ],
                );

                if (isCompact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      payOptions,
                      const SizedBox(height: 10),
                      payNowButton,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: payOptions),
                    const SizedBox(width: 10),
                    payNowButton,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _payOption({
    required String title,
    required String amount,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? const Color(0xFFC89200) : Colors.white,
                  width: 2.4,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFC89200),
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20 * 0.72,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22 * 0.72,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
