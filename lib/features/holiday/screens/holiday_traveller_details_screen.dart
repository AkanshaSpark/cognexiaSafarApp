import 'package:flutter/material.dart';

import 'package:cognexiai_safar/features/holiday/screens/holiday_booking_details_screen.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';

class HolidayTravellerDetailsScreen extends StatefulWidget {
  const HolidayTravellerDetailsScreen({
    super.key,
    required this.packageTitle,
    required this.packageImagePath,
    required this.packageDuration,
    required this.totalFare,
  });

  final String packageTitle;
  final String packageImagePath;
  final String packageDuration;
  final int totalFare;

  @override
  State<HolidayTravellerDetailsScreen> createState() =>
      _HolidayTravellerDetailsScreenState();
}

class _HolidayTravellerDetailsScreenState
    extends State<HolidayTravellerDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Rahul Sharma');
  final _mobileController = TextEditingController(text: '+91 98765 43210');
  final _emailController = TextEditingController(text: 'rahul.sharma@email.com');
  final _requestController = TextEditingController();

  int _adultCount = 2;
  int _childCount = 1;
  int _infantCount = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _requestController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final maxWidth = responsive.isDesktop
        ? 560.0
        : responsive.isTablet
            ? 520.0
            : double.infinity;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF111827),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, size: responsive.scaled(22)),
        ),
        centerTitle: true,
        title: Text(
          'Traveller Details',
          style: TextStyle(
            color: const Color(0xFF111827),
            fontSize: responsive.scaled(18),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                responsive.horizontalPadding,
                responsive.scaled(12),
                responsive.horizontalPadding,
                responsive.scaled(96),
              ),
              children: [
                _sectionTitle(responsive, 'Contact Details'),
                SizedBox(height: responsive.scaled(12)),
                _inputField(
                  responsive: responsive,
                  controller: _nameController,
                  label: 'Full Name',
                  textCapitalization: TextCapitalization.words,
                  validator: (value) => _required(value, 'Enter full name'),
                ),
                SizedBox(height: responsive.scaled(10)),
                _inputField(
                  responsive: responsive,
                  controller: _mobileController,
                  label: 'Mobile Number',
                  keyboardType: TextInputType.phone,
                  validator: (value) => _required(value, 'Enter mobile number'),
                ),
                SizedBox(height: responsive.scaled(10)),
                _inputField(
                  responsive: responsive,
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                SizedBox(height: responsive.scaled(24)),
                _sectionTitle(responsive, 'Travellers'),
                SizedBox(height: responsive.scaled(8)),
                _travellerStepper(
                  responsive: responsive,
                  title: 'Adult',
                  subtitle: '(12+ yrs)',
                  value: _adultCount,
                  min: 1,
                  onChanged: (value) => setState(() => _adultCount = value),
                ),
                _travellerStepper(
                  responsive: responsive,
                  title: 'Child',
                  subtitle: '(2-12 yrs)',
                  value: _childCount,
                  min: 0,
                  onChanged: (value) => setState(() => _childCount = value),
                ),
                _travellerStepper(
                  responsive: responsive,
                  title: 'Infant',
                  subtitle: '(Below 2 yrs)',
                  value: _infantCount,
                  min: 0,
                  onChanged: (value) => setState(() => _infantCount = value),
                ),
                SizedBox(height: responsive.scaled(18)),
                _sectionTitle(responsive, 'Special Requests (Optional)'),
                SizedBox(height: responsive.scaled(12)),
                _inputField(
                  responsive: responsive,
                  controller: _requestController,
                  label: 'Any special requests?',
                  maxLines: 4,
                  validator: null,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.horizontalPadding,
                responsive.scaled(10),
                responsive.horizontalPadding,
                responsive.scaled(12),
              ),
              child: SizedBox(
                width: double.infinity,
                height: responsive.scaled(50),
                child: FilledButton(
                  onPressed: _continueToBooking,
                  style: FilledButton.styleFrom(
                    backgroundColor: HolidayAppTheme.primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: responsive.scaled(15),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(HolidayResponsiveUtils responsive, String title) => Text(
        title,
        style: TextStyle(
          color: const Color(0xFF111827),
          fontSize: responsive.scaled(15),
          fontWeight: FontWeight.w900,
        ),
      );

  Widget _inputField({
    required HolidayResponsiveUtils responsive,
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        maxLines: maxLines,
        validator: validator,
        style: TextStyle(
          color: const Color(0xFF111827),
          fontSize: responsive.scaled(13),
          fontWeight: FontWeight.w800,
        ),
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: maxLines > 1,
          labelStyle: TextStyle(
            color: const Color(0xFF6B7280),
            fontSize: responsive.scaled(12),
            fontWeight: FontWeight.w700,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: label,
          hintStyle: TextStyle(
            color: const Color(0xFF9CA3AF),
            fontSize: responsive.scaled(12),
            fontWeight: FontWeight.w600,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: responsive.scaled(14),
            vertical: responsive.scaled(maxLines > 1 ? 14 : 13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: HolidayAppTheme.primaryGold,
              width: 1.2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: HolidayAppTheme.primaryGold),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: HolidayAppTheme.primaryGold,
              width: 1.2,
            ),
          ),
        ),
      );

  Widget _travellerStepper({
    required HolidayResponsiveUtils responsive,
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: responsive.scaled(8)),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: const Color(0xFF111827),
                  fontSize: responsive.scaled(13),
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(text: title),
                  TextSpan(
                    text: ' $subtitle',
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _stepperButton(
            responsive,
            icon: Icons.remove,
            enabled: value > min,
            onPressed: () => onChanged(value - 1),
          ),
          SizedBox(
            width: responsive.scaled(44),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF111827),
                fontSize: responsive.scaled(15),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _stepperButton(
            responsive,
            icon: Icons.add,
            enabled: value < 9,
            onPressed: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }

  Widget _stepperButton(
    HolidayResponsiveUtils responsive, {
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) =>
      SizedBox.square(
        dimension: responsive.scaled(34),
        child: IconButton.filled(
          onPressed: enabled ? onPressed : null,
          style: IconButton.styleFrom(
            backgroundColor: HolidayAppTheme.primaryGoldSoft,
            foregroundColor: HolidayAppTheme.primaryGold,
            disabledBackgroundColor: const Color(0xFFF3F4F6),
            disabledForegroundColor: const Color(0xFF9CA3AF),
            padding: EdgeInsets.zero,
          ),
          icon: Icon(icon, size: responsive.scaled(19)),
        ),
      );

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter email';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    return valid ? null : 'Enter a valid email';
  }

  void _continueToBooking() {
    if (_formKey.currentState?.validate() != true) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HolidayBookingDetailsScreen(
          pickupLocation: 'Mumbai',
          dropLocation: widget.packageTitle,
          carTitle: widget.packageTitle,
          carImagePath: widget.packageImagePath,
          tripDate: DateTime.now().add(const Duration(days: 21)),
          tripTime: const TimeOfDay(hour: 10, minute: 30),
          totalFare: widget.totalFare,
          seatsAndAc:
              '${widget.packageDuration} | $_adultCount Adult, $_childCount Child, $_infantCount Infant',
        ),
      ),
    );
  }
}
