// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:cognexiai_safar/features/holiday/services/holiday_ticket_download_service.dart';
import 'package:cognexiai_safar/features/holiday/theme/holiday_app_theme.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';
import 'package:cognexiai_safar/features/holiday/widgets/holiday_share_trip_dialog.dart';

class HolidayBookingConfirmedScreen extends StatefulWidget {
  const HolidayBookingConfirmedScreen({
    super.key,
    required this.pickupLocation,
    required this.dropLocation,
    required this.rideTitle,
    required this.carImagePath,
    required this.tripDate,
    required this.tripTime,
    required this.totalFare,
    this.openBookingSummaryOnStart = false,
    this.initialPaymentDone = false,
  });

  final String pickupLocation;
  final String dropLocation;
  final String rideTitle;
  final String carImagePath;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int totalFare;
  final bool openBookingSummaryOnStart;
  final bool initialPaymentDone;

  @override
  State<HolidayBookingConfirmedScreen> createState() =>
      _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<HolidayBookingConfirmedScreen> {
  final TextEditingController _leadNameController = TextEditingController();
  final TextEditingController _leadPhoneController = TextEditingController();
  final TextEditingController _leadEmailController = TextEditingController();
  final TextEditingController _leadAgeController = TextEditingController();
  String _leadGender = 'Male';
  bool _leadSaved = false;
  bool _isPaymentSuccessful = false;

  final List<_TravellerInfo> _coTravellers = <_TravellerInfo>[];

  @override
  void initState() {
    super.initState();
    _isPaymentSuccessful = widget.initialPaymentDone;
    if (!widget.openBookingSummaryOnStart) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final baseFare = (widget.totalFare * 0.84).round();
      const airportPickup = 500;
      const gst = 295;
      final discount = baseFare + airportPickup + gst - widget.totalFare;
      _openTicketSummary(
        context,
        baseFare: baseFare,
        airportPickup: airportPickup,
        gst: gst,
        discount: discount,
      );
    });
  }

  @override
  void dispose() {
    _leadNameController.dispose();
    _leadPhoneController.dispose();
    _leadEmailController.dispose();
    _leadAgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final edge = responsive.horizontalPadding;
    final radius = responsive.scaled(14);
    final baseFare = (widget.totalFare * 0.84).round();
    const airportPickup = 500;
    const gst = 295;
    final discount = baseFare + airportPickup + gst - widget.totalFare;

    return Scaffold(
      backgroundColor: HolidayAppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: HolidayAppTheme.pageBackground,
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
          'Booking Details',
          style: TextStyle(
            fontSize: responsive.scaled(20),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          padding: EdgeInsets.fromLTRB(
            edge,
            responsive.scaled(8),
            edge,
            responsive.scaled(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: _footerButton(
                  responsive: responsive,
                  label: 'Pay Now',
                  enabled: !_isPaymentSuccessful,
                  onTap: () => _onPayNowTap(context),
                ),
              ),
              SizedBox(height: responsive.scaled(8)),
              Row(
                children: [
                  Expanded(
                    child: _footerButton(
                      responsive: responsive,
                      label: 'Booking Summary',
                      enabled: !_isPaymentSuccessful,
                      onTap: () => _openTicketSummary(
                        context,
                        baseFare: baseFare,
                        airportPickup: airportPickup,
                        gst: gst,
                        discount: discount,
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.scaled(10)),
                  Expanded(
                    child: _footerButton(
                      responsive: responsive,
                      label: 'Share Ticket',
                      enabled: _isPaymentSuccessful,
                      onTap: _shareTicket,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(edge, responsive.scaled(8), edge, edge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _journeySummaryCard(context, responsive, radius),
            SizedBox(height: responsive.scaled(12)),
            _driverVehicleRow(responsive, radius),
            SizedBox(height: responsive.scaled(12)),
            _fareCard(
              responsive: responsive,
              radius: radius,
              baseFare: baseFare,
              airportPickup: airportPickup,
              gst: gst,
              discount: discount,
            ),
            SizedBox(height: responsive.scaled(12)),
          ],
        ),
      ),
    );
  }

  Widget _travellerCard(HolidayResponsiveUtils responsive, double radius) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(responsive, 'Ticket Contact Details'),
            SizedBox(height: responsive.scaled(10)),
            _leadTravellerBlock(responsive),
            SizedBox(height: responsive.scaled(10)),
            if (_coTravellers.isNotEmpty)
              ...List.generate(
                _coTravellers.length,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: responsive.scaled(10)),
                  child: _travellerViewTile(
                    responsive: responsive,
                    traveller: _coTravellers[index].copyWith(
                      role: 'Co-Traveller ${index + 1}',
                    ),
                    onEdit: () => _editCoTraveller(index),
                    onRemove: () {
                      setState(() => _coTravellers.removeAt(index));
                    },
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _showAddTravellerDialog,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Add Traveller'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFC89200),
                side: const BorderSide(color: Color(0xFFC89200)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.scaled(10)),
                ),
              ),
            ),
            SizedBox(height: responsive.scaled(8)),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            SizedBox(height: responsive.scaled(8)),
            Text(
              'Driver can contact lead traveller at: ${_leadPhoneText()}',
              style: TextStyle(
                fontSize: responsive.scaled(13),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      );

  Widget _leadTravellerBlock(HolidayResponsiveUtils responsive) {
    if (_leadSaved) {
      return _travellerViewTile(
        responsive: responsive,
        traveller: _leadTravellerFromInputs(),
        onEdit: () => setState(() => _leadSaved = false),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.scaled(10)),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(responsive.scaled(10)),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lead Traveller',
            style: TextStyle(
              fontSize: responsive.scaled(12),
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: responsive.scaled(8)),
          _inputField(
            responsive,
            controller: _leadNameController,
            hintText: 'Full Name',
            readOnly: _leadSaved,
          ),
          SizedBox(height: responsive.scaled(8)),
          _inputField(
            responsive,
            controller: _leadPhoneController,
            hintText: 'Phone Number',
            keyboardType: TextInputType.phone,
            readOnly: _leadSaved,
          ),
          SizedBox(height: responsive.scaled(8)),
          _inputField(
            responsive,
            controller: _leadEmailController,
            hintText: 'Email Address',
            keyboardType: TextInputType.emailAddress,
            readOnly: _leadSaved,
          ),
          SizedBox(height: responsive.scaled(8)),
          _inputField(
            responsive,
            controller: _leadAgeController,
            hintText: 'Age',
            keyboardType: TextInputType.number,
            readOnly: _leadSaved,
          ),
          SizedBox(height: responsive.scaled(8)),
          _GenderSelector(
            value: _leadGender,
            decoration: _genderDropdownDecoration(responsive),
            enabled: !_leadSaved,
            onChanged: (value) {
              setState(() => _leadGender = value);
            },
          ),
          SizedBox(height: responsive.scaled(8)),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _onLeadDone,
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _travellerViewTile({
    required HolidayResponsiveUtils responsive,
    required _TravellerInfo traveller,
    VoidCallback? onEdit,
    VoidCallback? onRemove,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(10)),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(responsive.scaled(10)),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  traveller.role,
                  style: TextStyle(
                    fontSize: responsive.scaled(12),
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (onEdit != null)
                  TextButton(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Edit'),
                  ),
                if (onRemove != null)
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                    color: const Color(0xFF8B6500),
                    tooltip: 'Remove traveller',
                  ),
              ],
            ),
            Text(
              traveller.name,
              style: TextStyle(
                fontSize: responsive.scaled(14),
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: responsive.scaled(4)),
            Text(
              'Phone: ${traveller.phone}',
              style: TextStyle(
                fontSize: responsive.scaled(12.5),
                color: const Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: responsive.scaled(2)),
            Text(
              'Email: ${traveller.email}',
              style: TextStyle(
                fontSize: responsive.scaled(12.5),
                color: const Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: responsive.scaled(2)),
            Text(
              'Age: ${traveller.age}   Gender: ${traveller.gender}',
              style: TextStyle(
                fontSize: responsive.scaled(12.5),
                color: const Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Widget _inputField(
    HolidayResponsiveUtils responsive, {
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) =>
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        decoration: InputDecoration(
          hintText: hintText,
          filled: true,
          fillColor: readOnly ? const Color(0xFFF8FAFC) : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(responsive.scaled(10)),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(responsive.scaled(10)),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      );

  InputDecoration _genderDropdownDecoration(HolidayResponsiveUtils responsive) =>
      InputDecoration(
        hintText: 'Select Gender',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsive.scaled(12),
          vertical: responsive.scaled(12),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.scaled(10)),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.scaled(10)),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsive.scaled(10)),
          borderSide: const BorderSide(color: Color(0xFFC89200), width: 1.3),
        ),
      );

  Future<void> _showAddTravellerDialog() async {
    final responsive = HolidayResponsiveUtils.of(context);
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final ageController = TextEditingController();
    var gender = 'Male';
    String? errorText;

    try {
      final traveller = await showDialog<_TravellerInfo>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Add Traveller'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(hintText: 'Full Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(hintText: 'Phone Number'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration:
                        const InputDecoration(hintText: 'Email Address'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Age'),
                  ),
                  const SizedBox(height: 8),
                  _GenderSelector(
                    value: gender,
                    decoration: _genderDropdownDecoration(responsive),
                    onChanged: (value) {
                      setDialogState(() => gender = value);
                    },
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: Color(0xFFD14343),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  final phone = phoneController.text.trim();
                  final email = emailController.text.trim();
                  final ageText = ageController.text.trim();
                  final age = int.tryParse(ageText);

                  if (name.isEmpty ||
                      phone.isEmpty ||
                      email.isEmpty ||
                      age == null ||
                      age <= 0) {
                    setDialogState(
                      () => errorText =
                          'Please fill all traveller details correctly.',
                    );
                    return;
                  }

                  FocusManager.instance.primaryFocus?.unfocus();
                  await Future<void>.delayed(
                    const Duration(milliseconds: 120),
                  );
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop(
                    _TravellerInfo(
                      role: '',
                      name: name,
                      phone: phone,
                      email: email,
                      age: age,
                      gender: gender,
                    ),
                  );
                },
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      );

      if (!mounted || traveller == null) return;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      setState(() => _coTravellers.add(traveller));
    } finally {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      nameController.dispose();
      phoneController.dispose();
      emailController.dispose();
      ageController.dispose();
    }
  }

  Future<void> _editCoTraveller(int index) async {
    final updatedTraveller = await _showTravellerEditor(
      traveller: _coTravellers[index].copyWith(
        role: 'Co-Traveller ${index + 1}',
      ),
    );

    if (!mounted || updatedTraveller == null) return;
    setState(
      () => _coTravellers[index] = updatedTraveller.copyWith(role: ''),
    );
  }

  Future<_TravellerInfo?> _showTravellerEditor({
    required _TravellerInfo traveller,
  }) async {
    final nameController = TextEditingController(text: traveller.name);
    final phoneController = TextEditingController(
      text: traveller.phone == 'Not Added' ? '' : traveller.phone,
    );
    final emailController = TextEditingController(
      text: traveller.email == 'Not Added' ? '' : traveller.email,
    );
    final ageController = TextEditingController(
      text: traveller.age > 0 ? traveller.age.toString() : '',
    );
    var gender = traveller.gender;
    String? errorText;

    try {
      return await showDialog<_TravellerInfo>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Edit ${traveller.role}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age'),
                  ),
                  const SizedBox(height: 8),
                  _GenderSelector(
                    value: gender,
                    decoration: const InputDecoration(labelText: 'Gender'),
                    onChanged: (value) {
                      setDialogState(() => gender = value);
                    },
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: Color(0xFFD14343),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final ageText = ageController.text.trim();
                  final parsedAge = int.tryParse(ageText);

                  if (name.isEmpty) {
                    setDialogState(
                      () => errorText = 'Please enter traveller name.',
                    );
                    return;
                  }

                  if (ageText.isNotEmpty &&
                      (parsedAge == null || parsedAge <= 0)) {
                    setDialogState(
                      () => errorText = 'Age must be a positive number.',
                    );
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    traveller.copyWith(
                      name: name,
                      phone: _valueOrNotAdded(phoneController.text),
                      email: _valueOrNotAdded(emailController.text),
                      age: parsedAge ?? 0,
                      gender: gender,
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );
    } finally {
      nameController.dispose();
      phoneController.dispose();
      emailController.dispose();
      ageController.dispose();
    }
  }

  String _valueOrNotAdded(String value) {
    final text = value.trim();
    return text.isEmpty ? 'Not Added' : text;
  }

  Future<void> _onLeadDone() async {
    final validationMessage = _validateLeadTraveller();
    if (validationMessage != null) {
      _showInfo(context, validationMessage);
      return;
    }

    FocusScope.of(context).unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    setState(() => _leadSaved = true);
  }

  String? _validateLeadTraveller() {
    final name = _leadNameController.text.trim();
    final phone = _leadPhoneController.text.trim();
    final email = _leadEmailController.text.trim();
    final ageText = _leadAgeController.text.trim();
    final age = int.tryParse(ageText);

    if (name.isEmpty) return 'Please enter lead traveller name.';
    if (phone.isEmpty) return 'Please enter lead traveller phone.';
    if (email.isEmpty) return 'Please enter lead traveller email.';
    if (age == null || age <= 0) return 'Please enter valid age.';
    return null;
  }

  _TravellerInfo _leadTravellerFromInputs() => _TravellerInfo(
        role: 'Lead Traveller',
        name: _leadNameController.text.trim(),
        phone: _leadPhoneController.text.trim(),
        email: _leadEmailController.text.trim(),
        age: int.tryParse(_leadAgeController.text.trim()) ?? 0,
        gender: _leadGender,
      );

  List<_TravellerInfo> _allTravellers() => <_TravellerInfo>[
        _leadTravellerFromInputs(),
        ...List.generate(
          _coTravellers.length,
          (index) => _coTravellers[index].copyWith(
            role: 'Co-Traveller ${index + 1}',
          ),
        ),
      ];

  List<_TravellerInfo> _allTravellersForSummary() => <_TravellerInfo>[
        _leadTravellerSummaryInfo(),
        ...List.generate(
          _coTravellers.length,
          (index) => _coTravellers[index].copyWith(
            role: 'Co-Traveller ${index + 1}',
          ),
        ),
      ];

  _TravellerInfo _leadTravellerSummaryInfo() {
    final name = _leadNameController.text.trim();
    final phone = _leadPhoneController.text.trim();
    final email = _leadEmailController.text.trim();
    final age = int.tryParse(_leadAgeController.text.trim()) ?? 0;

    return _TravellerInfo(
      role: 'Lead Traveller',
      name: name.isEmpty ? 'Not Added' : name,
      phone: phone.isEmpty ? 'Not Added' : phone,
      email: email.isEmpty ? 'Not Added' : email,
      age: age,
      gender: _leadGender,
    );
  }

  String _leadPhoneText() {
    final phone = _leadPhoneController.text.trim();
    return phone.isEmpty ? 'Not added yet' : phone;
  }

  Widget _journeySummaryCard(
    BuildContext context,
    HolidayResponsiveUtils responsive,
    double radius,
  ) {
    final timeText = widget.tripTime.format(context);
    final dateText = DateFormat('dd MMM, EEE').format(widget.tripDate);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.scaled(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(responsive, 'Journey Summary'),
          SizedBox(height: responsive.scaled(10)),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(responsive.scaled(10)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(responsive.scaled(10)),
                  child: Row(
                    children: [
                      Expanded(
                        child: _summaryTile(
                          responsive: responsive,
                          label: 'Pickup Location',
                          value: widget.pickupLocation,
                          icon: Icons.location_on_outlined,
                        ),
                      ),
                      _summaryDivider(responsive),
                      Expanded(
                        child: _summaryTile(
                          responsive: responsive,
                          label: 'Ride',
                          value: widget.rideTitle,
                          icon: Icons.local_taxi_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),
                Padding(
                  padding: EdgeInsets.all(responsive.scaled(10)),
                  child: Row(
                    children: [
                      Expanded(
                        child: _summaryTile(
                          responsive: responsive,
                          label: 'Drop Location',
                          value: widget.dropLocation,
                          icon: Icons.flight_land_outlined,
                        ),
                      ),
                      _summaryDivider(responsive),
                      Expanded(
                        child: _summaryTile(
                          responsive: responsive,
                          label: 'Date / Time',
                          value: '$dateText\n$timeText',
                          icon: Icons.calendar_month_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile({
    required HolidayResponsiveUtils responsive,
    required String label,
    required String value,
    required IconData icon,
  }) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              size: responsive.scaled(18), color: const Color(0xFF475569)),
          SizedBox(width: responsive.scaled(6)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: responsive.scaled(11.5),
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: responsive.scaled(2)),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: responsive.scaled(12.8),
                    color: const Color(0xFF111827),
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _summaryDivider(HolidayResponsiveUtils responsive) => Container(
        width: 1,
        height: responsive.scaled(48),
        color: const Color(0xFFE5E7EB),
      );

  Widget _driverVehicleRow(HolidayResponsiveUtils responsive, double radius) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final cardWidth = compact
              ? constraints.maxWidth
              : (constraints.maxWidth - responsive.scaled(8)) / 2;

          return Wrap(
            spacing: responsive.scaled(8),
            runSpacing: responsive.scaled(8),
            children: [
              SizedBox(
                  width: cardWidth, child: _vehicleCard(responsive, radius)),
              SizedBox(
                  width: cardWidth, child: _driverCard(responsive, radius)),
            ],
          );
        },
      );

  Widget _vehicleCard(HolidayResponsiveUtils responsive, double radius) =>
      Container(
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(responsive, 'Vehicle Details'),
            SizedBox(height: responsive.scaled(8)),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(responsive.scaled(10)),
                  child: Image.asset(
                    widget.carImagePath,
                    width: responsive.scaled(90),
                    height: responsive.scaled(56),
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: responsive.scaled(10)),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.scaled(8),
                      vertical: responsive.scaled(6),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEACB76),
                      borderRadius: BorderRadius.circular(responsive.scaled(8)),
                    ),
                    child: Text(
                      'DL 1C AB 1234',
                      style: TextStyle(
                        fontSize: responsive.scaled(14),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _driverCard(HolidayResponsiveUtils responsive, double radius) => Container(
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(responsive, 'Driver Details'),
            SizedBox(height: responsive.scaled(8)),
            Row(
              children: [
                CircleAvatar(
                  radius: responsive.scaled(22),
                  backgroundColor: const Color(0xFFE2E8F0),
                  child: Icon(
                    Icons.person,
                    size: responsive.scaled(24),
                    color: const Color(0xFF64748B),
                  ),
                ),
                SizedBox(width: responsive.scaled(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned Driver',
                        style: TextStyle(
                          fontSize: responsive.scaled(15),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      Text(
                        'Phone: +91 9811198111',
                        style: TextStyle(
                          fontSize: responsive.scaled(12),
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.scaled(10)),
            OutlinedButton(
              onPressed: () =>
                  _showInfo(context, 'Driver callback requested successfully.'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFC89200),
                side: const BorderSide(color: Color(0xFFC89200)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.scaled(10)),
                ),
              ),
              child: const Text('Request Call'),
            ),
          ],
        ),
      );

  Widget _fareCard({
    required HolidayResponsiveUtils responsive,
    required double radius,
    required int baseFare,
    required int airportPickup,
    required int gst,
    required int discount,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle(responsive, 'Fare & Payment Summary'),
            SizedBox(height: responsive.scaled(8)),
            _fareRow(responsive, 'Base Fare', _rupees(baseFare)),
            _fareRow(
                responsive, 'Airport Pickup Charge', _rupees(airportPickup)),
            _fareRow(responsive, 'GST', _rupees(gst)),
            _fareRow(
              responsive,
              'Discount Applied (20%)',
              '-${_rupees(discount)}',
              labelColor: const Color(0xFFC89200),
              valueColor: const Color(0xFFC89200),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: responsive.scaled(8)),
              child: const Divider(height: 1, color: Color(0xFFE5E7EB)),
            ),
            _fareRow(
              responsive,
              'Final Payment Details',
              _rupees(widget.totalFare),
              bold: true,
            ),
            SizedBox(height: responsive.scaled(4)),
            Text(
              'Paid via Credit/Debit Card (saved)',
              style: TextStyle(
                fontSize: responsive.scaled(12),
                color: const Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );

  Widget _fareRow(
    HolidayResponsiveUtils responsive,
    String label,
    String value, {
    bool bold = false,
    Color? labelColor,
    Color? valueColor,
  }) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.scaled(2.5)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: responsive.scaled(bold ? 16 : 14),
                  color: labelColor ?? const Color(0xFF1F2937),
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: responsive.scaled(bold ? 16 : 14),
                color: valueColor ?? const Color(0xFF111827),
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  Widget _footerButton({
    required HolidayResponsiveUtils responsive,
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
  }) =>
      ElevatedButton(
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC89200),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE5E7EB),
          disabledForegroundColor: const Color(0xFF94A3B8),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsive.scaled(12)),
          ),
          padding: EdgeInsets.symmetric(vertical: responsive.scaled(12)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: responsive.scaled(13),
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _sectionTitle(HolidayResponsiveUtils responsive, String title) => Text(
        title,
        style: TextStyle(
          fontSize: responsive.scaled(24) * 0.8,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      );

  String _rupees(int amount) {
    final format = NumberFormat('#,##0', 'en_IN');
    return 'Rs ${format.format(amount)}';
  }

  Future<void> _onPayNowTap(BuildContext context) async {
    setState(() => _isPaymentSuccessful = true);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Payment Successful'),
        content: const Text('Payment done successfully.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (!context.mounted) return;
  }

  Future<void> _openTicketSummary(
    BuildContext context, {
    required int baseFare,
    required int airportPickup,
    required int gst,
    required int discount,
  }) async {
    final paidFromSummary = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _buildTicketSummaryScreen(
          baseFare: baseFare,
          airportPickup: airportPickup,
          gst: gst,
          discount: discount,
        ),
      ),
    );

    if (!mounted || paidFromSummary != true) return;
    setState(() => _isPaymentSuccessful = true);
  }

  _TicketSummaryScreen _buildTicketSummaryScreen({
    required int baseFare,
    required int airportPickup,
    required int gst,
    required int discount,
  }) =>
      _TicketSummaryScreen(
        ticketId: 'CB-${DateFormat('yyyyMMdd-HHmmss').format(DateTime.now())}',
        travellers: List<_TravellerInfo>.from(_allTravellersForSummary()),
        pickupLocation: widget.pickupLocation,
        dropLocation: widget.dropLocation,
        rideTitle: widget.rideTitle,
        tripDate: widget.tripDate,
        tripTime: widget.tripTime,
        baseFare: baseFare,
        airportPickup: airportPickup,
        gst: gst,
        discount: discount,
        totalFare: widget.totalFare,
        driverName: 'Assigned Driver',
        driverPhone: '+91 9811198111',
        vehicleNumber: 'DL 1C AB 1234',
        initialPaymentDone: _isPaymentSuccessful,
      );

  Future<void> _shareTicket() async {
    if (!_isPaymentSuccessful) {
      _showInfo(context, 'Please complete payment first.');
      return;
    }

    final traveller = _leadTravellerSummaryInfo();
    await showHolidayShareTripDialog(
      context: context,
      shareText: _ticketShareText(),
      trackingLink: _trackingLink(),
      recipientName: traveller.name,
      recipientRole: traveller.role,
    );
  }

  String _ticketShareText() => 'Holiday Ticket\n'
      'Pickup: ${widget.pickupLocation}\n'
      'Drop: ${widget.dropLocation}\n'
      'Ride: ${widget.rideTitle}\n'
      'Date: ${DateFormat('dd MMM yyyy').format(widget.tripDate)}\n'
      'Time: ${widget.tripTime.format(context)}\n'
      'Amount: ${_rupees(widget.totalFare)}\n'
      'Track: ${_trackingLink()}';

  String _trackingLink() {
    final tripKey = DateFormat('yyyyMMddHHmm').format(
      DateTime(
        widget.tripDate.year,
        widget.tripDate.month,
        widget.tripDate.day,
        widget.tripTime.hour,
        widget.tripTime.minute,
      ),
    );
    return 'https://cognexiai-safar.app/Holiday/track/$tripKey';
  }

  Future<void> _showDownloadDialog(
    BuildContext context, {
    required int baseFare,
    required int airportPickup,
    required int gst,
    required int discount,
  }) async {
    if (!_isPaymentSuccessful) {
      _showInfo(context, 'Please complete payment first.');
      return;
    }

    final validationMessage = _validateLeadTraveller();
    if (validationMessage != null) {
      _showInfo(context, validationMessage);
      return;
    }
    if (!_leadSaved) {
      _showInfo(context, 'Please click Done on lead traveller first.');
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Ticket'),
        content: const Text(
          'Do you want to download the full ticket PDF now?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _downloadTicketPdf(
                context,
                baseFare: baseFare,
                airportPickup: airportPickup,
                gst: gst,
                discount: discount,
              );
            },
            child: const Text('Share Ticket'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadTicketPdf(
    BuildContext context, {
    required int baseFare,
    required int airportPickup,
    required int gst,
    required int discount,
  }) async {
    try {
      final now = DateTime.now();
      final ticketId = 'CB-${DateFormat('yyyyMMdd-HHmmss').format(now)}';
      final tripDateText = DateFormat('dd MMM yyyy').format(widget.tripDate);
      final tripTimeText = widget.tripTime.format(context);
      final allTravellers = _allTravellers();

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (_) => [
            pw.Text(
              'Holiday Booking Ticket',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text('Ticket ID: $ticketId'),
            pw.Text(
                'Generated On: ${DateFormat('dd MMM yyyy, hh:mm a').format(now)}'),
            pw.SizedBox(height: 16),
            _pdfSection(
              title: 'Journey Details',
              rows: [
                ['Pickup Location', widget.pickupLocation],
                ['Drop Location', widget.dropLocation],
                ['Ride', widget.rideTitle],
                ['Date', tripDateText],
                ['Time', tripTimeText],
              ],
            ),
            pw.SizedBox(height: 12),
            _pdfSection(
              title: 'Driver & Vehicle',
              rows: const [
                ['Driver', 'Assigned Driver'],
                ['Driver Phone', '+91 9811198111'],
                ['Vehicle Number', 'DL 1C AB 1234'],
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Ticket Contact Details',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellAlignment: pw.Alignment.centerLeft,
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey300),
              headers: const [
                'Role',
                'Name',
                'Phone',
                'Email',
                'Age',
                'Gender'
              ],
              data: allTravellers
                  .map(
                    (traveller) => [
                      traveller.role,
                      traveller.name,
                      traveller.phone,
                      traveller.email,
                      traveller.age.toString(),
                      traveller.gender,
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 12),
            _pdfSection(
              title: 'Fare Details',
              rows: [
                ['Base Fare', _rupees(baseFare)],
                ['Airport Pickup Charge', _rupees(airportPickup)],
                ['GST', _rupees(gst)],
                ['Discount', '-${_rupees(discount)}'],
                ['Final Total', _rupees(widget.totalFare)],
              ],
            ),
          ],
        ),
      );

      final fileName =
          'Holiday_ticket_${DateFormat('yyyyMMdd_HHmmss').format(now)}.pdf';
      final savedAt = await downloadHolidayTicketPdf(
        fileName: fileName,
        pdfBytes: await doc.save(),
      );

      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ticket Downloaded'),
          content: Text('Ticket saved successfully.\n$savedAt'),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (error) {
      if (!context.mounted) return;
      _showInfo(context, 'Download failed: $error');
    }
  }

  pw.Widget _pdfSection({
    required String title,
    required List<List<String>> rows,
  }) =>
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 6),
            ...rows.map(
              (row) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        row[0],
                        style: const pw.TextStyle(
                          color: PdfColors.grey700,
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        row[1],
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  void _showInfo(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

class _TicketSummaryScreen extends StatefulWidget {
  const _TicketSummaryScreen({
    required this.ticketId,
    required this.travellers,
    required this.pickupLocation,
    required this.dropLocation,
    required this.rideTitle,
    required this.tripDate,
    required this.tripTime,
    required this.baseFare,
    required this.airportPickup,
    required this.gst,
    required this.discount,
    required this.totalFare,
    required this.driverName,
    required this.driverPhone,
    required this.vehicleNumber,
    required this.initialPaymentDone,
  });

  final String ticketId;
  final List<_TravellerInfo> travellers;
  final String pickupLocation;
  final String dropLocation;
  final String rideTitle;
  final DateTime tripDate;
  final TimeOfDay tripTime;
  final int baseFare;
  final int airportPickup;
  final int gst;
  final int discount;
  final int totalFare;
  final String driverName;
  final String driverPhone;
  final String vehicleNumber;
  final bool initialPaymentDone;

  @override
  State<_TicketSummaryScreen> createState() => _TicketSummaryScreenState();
}

class _TicketSummaryScreenState extends State<_TicketSummaryScreen> {
  late List<_TravellerInfo> _travellers;
  late bool _isPaymentSuccessful;

  @override
  void initState() {
    super.initState();
    _travellers = List<_TravellerInfo>.from(widget.travellers);
    _isPaymentSuccessful = widget.initialPaymentDone;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = HolidayResponsiveUtils.of(context);
    final edge = responsive.horizontalPadding;
    final radius = responsive.scaled(14);
    final tripDateText = DateFormat('dd MMM yyyy').format(widget.tripDate);
    final tripTimeText = widget.tripTime.format(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _isPaymentSuccessful);
      },
      child: Scaffold(
        backgroundColor: HolidayAppTheme.pageBackground,
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFFFFF),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: const Color(0xFF111827),
          leading: IconButton(
            onPressed: () => Navigator.pop(context, _isPaymentSuccessful),
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Text(
            'Ticket Summary',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(edge, responsive.scaled(8), edge, edge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _card(
                responsive: responsive,
                radius: radius,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ticket ID: ${widget.ticketId}',
                      style: TextStyle(
                        fontSize: responsive.scaled(13.5),
                        color: const Color(0xFFC89200),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: responsive.scaled(4)),
                    Text(
                      'Holiday Booking Confirmed',
                      style: TextStyle(
                        fontSize: responsive.scaled(16),
                        color: const Color(0xFF111827),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: responsive.scaled(10)),
              _card(
                responsive: responsive,
                radius: radius,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(responsive, 'Journey & Holiday Details'),
                    SizedBox(height: responsive.scaled(8)),
                    _detailRow(
                      responsive,
                      'Pickup Location',
                      widget.pickupLocation,
                    ),
                    _detailRow(
                        responsive, 'Drop Location', widget.dropLocation),
                    _detailRow(responsive, 'Holiday', widget.rideTitle),
                    _detailRow(responsive, 'Date', tripDateText),
                    _detailRow(responsive, 'Time', tripTimeText),
                  ],
                ),
              ),
              SizedBox(height: responsive.scaled(10)),
              _card(
                responsive: responsive,
                radius: radius,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(responsive, 'Driver & Vehicle'),
                    SizedBox(height: responsive.scaled(8)),
                    _detailRow(responsive, 'Driver', widget.driverName),
                    _detailRow(responsive, 'Driver Phone', widget.driverPhone),
                    _detailRow(
                      responsive,
                      'Vehicle Number',
                      widget.vehicleNumber,
                    ),
                  ],
                ),
              ),
              SizedBox(height: responsive.scaled(10)),
              _card(
                responsive: responsive,
                radius: radius,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(responsive, 'Fare Details'),
                    SizedBox(height: responsive.scaled(8)),
                    _detailRow(
                      responsive,
                      'Base Fare',
                      _rupees(widget.baseFare),
                    ),
                    _detailRow(
                      responsive,
                      'Airport Pickup Charge',
                      _rupees(widget.airportPickup),
                    ),
                    _detailRow(responsive, 'GST', _rupees(widget.gst)),
                    _detailRow(
                      responsive,
                      'Discount',
                      '-${_rupees(widget.discount)}',
                    ),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: responsive.scaled(6)),
                      child: const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    ),
                    _detailRow(
                      responsive,
                      'Final Total',
                      _rupees(widget.totalFare),
                      bold: true,
                    ),
                  ],
                ),
              ),
              SizedBox(height: responsive.scaled(10)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPaymentSuccessful ? null : _openPaymentDetails,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC89200),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE5E7EB),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                    elevation: 0,
                    padding:
                        EdgeInsets.symmetric(vertical: responsive.scaled(13)),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(responsive.scaled(10)),
                    ),
                  ),
                  child: Text(
                    _isPaymentSuccessful ? 'Payment Completed' : 'Pay Now',
                    style: TextStyle(
                      fontSize: responsive.scaled(13.5),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPaymentDetails() async {
    setState(() => _isPaymentSuccessful = true);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Payment Successful'),
        content: const Text('Payment done successfully.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC89200),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _showTravellerPicker() async {
    final selectedIndex = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          itemCount: _travellers.length,
          separatorBuilder: (_, __) =>
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
          itemBuilder: (context, index) {
            final traveller = _travellers[index];
            return ListTile(
              onTap: () => Navigator.pop(sheetContext, index),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(
                traveller.role,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${traveller.name} - ${traveller.phone}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(
                Icons.edit_outlined,
                color: Color(0xFFC89200),
              ),
            );
          },
        ),
      ),
    );

    if (!mounted || selectedIndex == null) return;
    await _editTraveller(selectedIndex);
  }

  Future<void> _editTraveller(int index) async {
    final traveller = _travellers[index];
    final nameController = TextEditingController(text: traveller.name);
    final phoneController = TextEditingController(
      text: traveller.phone == 'Not Added' ? '' : traveller.phone,
    );
    final emailController = TextEditingController(
      text: traveller.email == 'Not Added' ? '' : traveller.email,
    );
    final ageController = TextEditingController(
      text: traveller.age > 0 ? traveller.age.toString() : '',
    );
    var gender = traveller.gender;
    String? errorText;

    try {
      final updatedTraveller = await showDialog<_TravellerInfo>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Edit ${traveller.role}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age'),
                  ),
                  const SizedBox(height: 8),
                  _GenderSelector(
                    value: gender,
                    decoration: const InputDecoration(labelText: 'Gender'),
                    onChanged: (value) {
                      setDialogState(() => gender = value);
                    },
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: Color(0xFFD14343),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final ageText = ageController.text.trim();
                  final parsedAge = int.tryParse(ageText);

                  if (name.isEmpty) {
                    setDialogState(
                      () => errorText = 'Please enter traveller name.',
                    );
                    return;
                  }

                  if (ageText.isNotEmpty &&
                      (parsedAge == null || parsedAge <= 0)) {
                    setDialogState(
                      () => errorText = 'Age must be a positive number.',
                    );
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    traveller.copyWith(
                      name: name,
                      phone: _valueOrNotAdded(phoneController.text),
                      email: _valueOrNotAdded(emailController.text),
                      age: parsedAge ?? 0,
                      gender: gender,
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );

      if (!mounted || updatedTraveller == null) return;
      setState(() => _travellers[index] = updatedTraveller);
    } finally {
      nameController.dispose();
      phoneController.dispose();
      emailController.dispose();
      ageController.dispose();
    }
  }

  String _valueOrNotAdded(String value) {
    final text = value.trim();
    return text.isEmpty ? 'Not Added' : text;
  }

  Widget _card({
    required HolidayResponsiveUtils responsive,
    required double radius,
    required Widget child,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(responsive.scaled(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: child,
      );

  Widget _sectionTitle(HolidayResponsiveUtils responsive, String title) => Text(
        title,
        style: TextStyle(
          fontSize: responsive.scaled(15),
          color: const Color(0xFF111827),
          fontWeight: FontWeight.w800,
        ),
      );

  Widget _detailRow(
    HolidayResponsiveUtils responsive,
    String label,
    String value, {
    bool bold = false,
  }) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.scaled(2.5)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: responsive.scaled(130),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: responsive.scaled(12.5),
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: responsive.scaled(13),
                  color: const Color(0xFF111827),
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );

  String _rupees(int amount) {
    final format = NumberFormat('#,##0', 'en_IN');
    return 'Rs ${format.format(amount)}';
  }
}

class _GenderSelector extends StatelessWidget {
  const _GenderSelector({
    required this.value,
    required this.onChanged,
    required this.decoration,
    this.enabled = true,
  });

  static const List<String> _options = ['Male', 'Female', 'Other'];

  final String value;
  final ValueChanged<String> onChanged;
  final InputDecoration decoration;
  final bool enabled;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: decoration.copyWith(
          enabled: enabled,
          fillColor: enabled ? Colors.white : const Color(0xFFF8FAFC),
        ),
        child: PopupMenuButton<String>(
          initialValue: value,
          tooltip: 'Select gender',
          color: Colors.white,
          enabled: enabled,
          onSelected: onChanged,
          itemBuilder: (context) => _options
              .map(
                (option) => PopupMenuItem<String>(
                  value: option,
                  child: Text(option),
                ),
              )
              .toList(),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF64748B),
              ),
            ],
          ),
        ),
      );
}

class _TravellerInfo {
  const _TravellerInfo({
    required this.role,
    required this.name,
    required this.phone,
    required this.email,
    required this.age,
    required this.gender,
  });

  final String role;
  final String name;
  final String phone;
  final String email;
  final int age;
  final String gender;

  _TravellerInfo copyWith({
    String? role,
    String? name,
    String? phone,
    String? email,
    int? age,
    String? gender,
  }) =>
      _TravellerInfo(
        role: role ?? this.role,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        age: age ?? this.age,
        gender: gender ?? this.gender,
      );
}
