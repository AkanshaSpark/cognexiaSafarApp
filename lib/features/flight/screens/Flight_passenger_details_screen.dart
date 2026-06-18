import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'flight_payment_screen.dart';

class PassengerDetailsScreen extends StatefulWidget {
  final String airline;
  final String flightCode;
  final String from;
  final String to;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String date;
  final String totalAmount;
  final String bookingType;
  final String travellerClass;

  const PassengerDetailsScreen({
    super.key,
    required this.airline,
    required this.flightCode,
    required this.from,
    required this.to,
    required this.departTime,
    required this.arriveTime,
    required this.duration,
    required this.date,
    required this.totalAmount,
    required this.bookingType,
    required this.travellerClass,
  });

  @override
  State<PassengerDetailsScreen> createState() => _PassengerDetailsScreenState();
}

class _PassengerFormData {
  final TextEditingController firstName = TextEditingController();
  final TextEditingController lastName = TextEditingController();
  final TextEditingController age = TextEditingController();
  String gender = 'Male';
  String type = 'Adult';

  _PassengerFormData();

  void dispose() {
    firstName.dispose();
    lastName.dispose();
    age.dispose();
  }
}

class _PassengerDetailsScreenState extends State<PassengerDetailsScreen>
    with TickerProviderStateMixin {
  static const int _maxTravellers = 6;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final List<_PassengerFormData> _passengers = <_PassengerFormData>[];

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _gstCompanyController = TextEditingController();
  final TextEditingController _gstNumberController = TextEditingController();

  bool _autoValidate = false;
  bool _gstExpanded = false;

  @override
  void initState() {
    super.initState();
    _addPassenger();
  }

  @override
  void dispose() {
    for (final passenger in _passengers) {
      passenger.dispose();
    }
    _phoneController.dispose();
    _emailController.dispose();
    _gstCompanyController.dispose();
    _gstNumberController.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _addPassenger() {
    if (_passengers.length >= _maxTravellers) {
      _showSnack('Maximum $_maxTravellers travellers allowed');
      return;
    }

    setState(() {
      _passengers.add(_PassengerFormData());
    });
  }

  void _removePassenger(int index) {
    if (_passengers.length == 1) {
      _showSnack('At least one passenger is required');
      return;
    }
    setState(() {
      _passengers[index].dispose();
      _passengers.removeAt(index);
    });
  }

  void _proceedToPayment() {
    setState(() {
      _autoValidate = true;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      _showSnack('Please complete required traveller and contact details');
      return;
    }

    FocusScope.of(context).unfocus();
    final passengerPayload =
        _passengers
            .map(
              (passenger) => <String, String>{
                'name':
                    '${passenger.firstName.text.trim()} ${passenger.lastName.text.trim()}'
                        .trim(),
                'type': passenger.type,
              },
            )
            .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => FlightPaymentScreen(
              totalAmount: widget.totalAmount,
              journeyDetails: '${widget.from} -> ${widget.to}',
              airline: widget.airline,
              flightCode: widget.flightCode,
              from: widget.from,
              to: widget.to,
              departTime: widget.departTime,
              arriveTime: widget.arriveTime,
              duration: widget.duration,
              date: widget.date,
              passengers: passengerPayload,
              selectedAddons: const <String, String>{
                'seat': 'Not selected',
                'meal': 'Not selected',
                'baggage': 'Standard',
              },
            ),
      ),
    );
  }

  String _passengerHeading(int index) {
    final currentType = _passengers[index].type;
    int count = 0;

    for (int i = 0; i <= index; i++) {
      if (_passengers[i].type == currentType) {
        count++;
      }
    }

    return '$currentType $count';
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'Child':
        return Colors.orange.shade700;
      case 'Infant':
        return Colors.purple.shade400;
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F7FC),
        appBar: AppBar(
          title: const Text('Passenger Details'),
          backgroundColor: FlightBrandColors.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        bottomNavigationBar: _buildBottomBar(),
        body: AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: _formKey,
            autovalidateMode:
                _autoValidate
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  _buildFlightStrip(),
                  const SizedBox(height: 14),
                  _buildPassengerSection(),
                  const SizedBox(height: 14),
                  _buildContactSection(),
                  const SizedBox(height: 14),
                  _buildGstSection(),
                  const SizedBox(height: 14),
                  _buildImportantNote(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFlightStrip() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            FlightBrandColors.primaryBlue,
            Color.alphaBlend(
              Colors.black.withValues(alpha: 0.12),
              FlightBrandColors.primaryBlue,
            ),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: FlightBrandColors.primaryBlue.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.bookingType == 'flight'
                  ? Icons.flight_rounded
                  : Icons.directions_bus_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.from} -> ${widget.to}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.departTime} - ${widget.arriveTime} | ${widget.date}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.airline,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                widget.flightCode,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerSection() {
    return Column(
      children: [
        _sectionHeader(
          title: 'Traveller Details',
          subtitle: 'Add names exactly as per government ID',
          icon: Icons.badge_outlined,
          trailing: Text(
            '${_passengers.length}/$_maxTravellers',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.blueGrey.shade600,
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          child: Column(
            children: List.generate(_passengers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _buildPassengerCard(index),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDDE8F6)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Max $_maxTravellers travellers allowed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey.shade700,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed:
                      _passengers.length >= _maxTravellers
                          ? null
                          : _addPassenger,
                  style: FilledButton.styleFrom(
                    backgroundColor: FlightBrandColors.primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: FlightBrandColors.primaryBlue.withValues(
                      alpha: 0.45,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: const Text(
                    'Add Traveller',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPassengerCard(int index) {
    final passenger = _passengers[index];
    final heading = _passengerHeading(index);
    final typeColor = _typeColor(passenger.type);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: typeColor,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  heading,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              if (_passengers.length > 1)
                IconButton(
                  onPressed: () => _removePassenger(index),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade400,
                  ),
                  splashRadius: 20,
                  tooltip: 'Remove traveller',
                ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTypeSelector(index),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _inputField(
                  label: 'First Name',
                  controller: passenger.firstName,
                  hint: 'As on ID',
                  icon: Icons.person_outline_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'First name is required';
                    }
                    return null;
                  },
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _inputField(
                  label: 'Last Name',
                  controller: passenger.lastName,
                  hint: 'As on ID',
                  icon: Icons.person_outline_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Last name is required';
                    }
                    return null;
                  },
                  textCapitalization: TextCapitalization.words,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _inputField(
                  label: 'Age',
                  controller: passenger.age,
                  hint: 'e.g. 28',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Age is required';
                    }
                    final age = int.tryParse(value.trim());
                    if (age == null || age < 1 || age > 120) {
                      return 'Enter valid age';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _buildGenderSelector(index)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector(int index) {
    final passenger = _passengers[index];
    const types = ['Adult', 'Child', 'Infant'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Traveller Type'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              types.map((type) {
                final selected = passenger.type == type;
                final color = _typeColor(type);

                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : color,
                    fontWeight: FontWeight.w700,
                  ),
                  selectedColor: color,
                  backgroundColor: color.withValues(alpha: 0.12),
                  side: BorderSide(color: color.withValues(alpha: 0.4)),
                  onSelected: (_) {
                    setState(() {
                      passenger.type = type;
                    });
                  },
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildGenderSelector(int index) {
    final passenger = _passengers[index];
    const genders = ['Male', 'Female', 'Other'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Gender'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD7E4F5)),
          ),
          child: Row(
            children:
                genders.map((gender) {
                  final selected = passenger.gender == gender;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          passenger.gender = gender;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color:
                              selected
                                  ? FlightBrandColors.primaryBlue
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          gender,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                selected
                                    ? Colors.white
                                    : Colors.blueGrey.shade700,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildContactSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionIcon(Icons.contact_phone_rounded),
              const SizedBox(width: 10),
              const Text(
                'Contact Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Booking details and updates will be sent to these contacts.',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
          ),
          const SizedBox(height: 14),
          _inputField(
            label: 'Mobile Number',
            controller: _phoneController,
            hint: '9876543210',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Mobile number is required';
              }
              if (value.trim().length < 10) {
                return 'Enter valid mobile number';
              }
              return null;
            },
            helperText: 'Use an active number for OTP and booking alerts',
          ),
          const SizedBox(height: 12),
          _inputField(
            label: 'Email Address',
            controller: _emailController,
            hint: 'you@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email address is required';
              }
              final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
              if (!emailRegex.hasMatch(value.trim())) {
                return 'Enter valid email address';
              }
              return null;
            },
            helperText: 'Ticket and invoice will be delivered on this email',
          ),
        ],
      ),
    );
  }

  Widget _buildGstSection() {
    return _card(
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _gstExpanded = !_gstExpanded),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  _sectionIcon(Icons.receipt_long_rounded),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'GST / Invoice Details (Optional)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _gstExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.blueGrey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOut,
            child:
                _gstExpanded
                    ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: [
                          _inputField(
                            label: 'Company Name',
                            controller: _gstCompanyController,
                            hint: 'Enter registered company name',
                            icon: Icons.business_rounded,
                          ),
                          const SizedBox(height: 12),
                          _inputField(
                            label: 'GST Number',
                            controller: _gstNumberController,
                            hint: '22AAAAA0000A1Z5',
                            icon: Icons.confirmation_number_outlined,
                            textCapitalization: TextCapitalization.characters,
                            helperText: 'Optional for business invoice',
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildImportantNote() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: Colors.amber.shade700,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Names must match your government ID. Incorrect details may lead to boarding denial.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.amber.shade800,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total Price',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.totalAmount,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: FlightBrandColors.primaryBlue,
                    ),
                  ),
                  Text(
                    '${_passengers.length} Traveller${_passengers.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blueGrey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: _proceedToPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: FlightBrandColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Continue to Payment',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDDE7F5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionIcon(icon),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _sectionIcon(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: FlightBrandColors.iconBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: FlightBrandColors.primaryBlue),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.blueGrey.shade600,
        letterSpacing: 0.35,
      ),
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            helperMaxLines: 2,
            helperStyle: TextStyle(
              color: Colors.blueGrey.shade500,
              fontSize: 10.5,
              height: 1.2,
            ),
            prefixIcon:
                Icon(icon, color: FlightBrandColors.primaryBlue, size: 20),
            filled: true,
            fillColor: const Color(0xFFF7FAFF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD6E3F4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: FlightBrandColors.primaryBlue,
                width: 1.4,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400, width: 1.4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}
