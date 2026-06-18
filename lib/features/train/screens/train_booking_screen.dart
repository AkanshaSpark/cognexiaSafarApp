import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cognexiai_safar/features/train/models/train_fare_option.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';
import 'package:cognexiai_safar/features/train/models/train_search_query.dart';
import 'package:cognexiai_safar/features/train/models/train_booking_model.dart';
import 'package:cognexiai_safar/features/train/models/train_traveller.dart';
import 'package:cognexiai_safar/features/train/screens/train_ticket_screen.dart';
import 'package:cognexiai_safar/features/train/services/train_booking_service.dart';
import 'package:cognexiai_safar/features/train/services/train_masterlist_service.dart'; // ← ADD THIS

const _kOrange     = Color(0xFFFF8C42);
const _kOrangeSoft = Color(0xFFFFF1E8);
const _kPageBg     = Color(0xFFFFF6F0);
const _kCardBorder = Color(0xFFFFD9BF);
const _kTextDark   = Color(0xFF303030);

// ─── REMOVED: _kMasterlist local list ────────────────────────────────────────
// Now using TrainMasterlistService.instance.passengers instead

class _Passenger {
  _Passenger({
    required this.name,
    required this.gender,
    required this.age,
    required this.berth,
    this.foodPreference = 'Veg',
  });
  String name, gender, age, berth, foodPreference;
}

class TrainBookingScreen extends StatefulWidget {
  const TrainBookingScreen({
    super.key,
    required this.query,
    required this.train,
    required this.selectedFare,
    required this.initialBoardingStation,
  });

  final TrainSearchQuery query;
  final TrainModel train;
  final TrainFareOption selectedFare;
  final String initialBoardingStation;

  @override
  State<TrainBookingScreen> createState() => _TrainBookingScreenState();
}

class _TrainBookingScreenState extends State<TrainBookingScreen> {
  String _userId = '';
  bool _userLinked = false;
  late String _boardingStation;
  late List<_Passenger> _passengers;
  String _mobile = '';
  String _email = '';
  String _selectedState = 'MAHARASHTRA';
  bool _travelInsurance = true;
  bool _autoUpgradation = false;
  bool _isSubmitting = false;

  static const _indianStates = [
    'ANDHRA PRADESH','ARUNACHAL PRADESH','ASSAM','BIHAR','CHHATTISGARH',
    'GOA','GUJARAT','HARYANA','HIMACHAL PRADESH','JHARKHAND','KARNATAKA',
    'KERALA','MADHYA PRADESH','MAHARASHTRA','MANIPUR','MEGHALAYA','MIZORAM',
    'NAGALAND','ODISHA','PUNJAB','RAJASTHAN','SIKKIM','TAMIL NADU',
    'TELANGANA','TRIPURA','UTTAR PRADESH','UTTARAKHAND','WEST BENGAL','DELHI',
  ];

  @override
  void initState() {
    super.initState();
    _boardingStation = widget.initialBoardingStation;
    _passengers = [];
  }

  void _addPassenger() {
    if (_passengers.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Maximum 4 passengers allowed'),
        backgroundColor: _kOrange,
      ));
      return;
    }
    _openEditSheet(
      _Passenger(name: '', gender: 'Male', age: '', berth: 'No Preference'),
      isNew: true,
    );
  }

  // ── Open masterlist — now reads from TrainMasterlistService ───────────────
  void _openMasterlist() {
    final remaining = 4 - _passengers.length;
    if (remaining == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Maximum 4 passengers allowed'),
        backgroundColor: _kOrange,
      ));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MasterlistSheet(
        // ↓ Always reads live list from singleton — deletions are reflected
        masterlist: TrainMasterlistService.instance.passengers,
        maxSelect: remaining,
        onConfirm: (selected) {
          setState(() {
            for (final t in selected) {
              _passengers.add(_Passenger(
                name: t.fullName,
                gender: _normaliseGender(t.gender),
                age: t.age,
                berth: t.berthPreference,
                foodPreference: t.foodPreference,
              ));
            }
          });
        },
        // ↓ NEW: rebuild screen so passenger count in header updates
        onMasterlistChanged: () => setState(() {}),
      ),
    );
  }

  String _normaliseGender(String raw) {
    final lower = raw.toLowerCase();
    if (lower.startsWith('f')) return 'Female';
    if (lower.startsWith('o')) return 'Other';
    return 'Male';
  }

  void _openEditSheet(_Passenger passenger, {bool isNew = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditPassengerSheet(
        passenger: passenger,
        isNew: isNew,
        onSave: (updated) {
          setState(() {
            if (isNew) {
              _passengers.add(updated);
            } else {
              final idx = _passengers.indexOf(passenger);
              if (idx != -1) _passengers[idx] = updated;
            }
          });
        },
        onDelete: isNew
            ? null
            : () => setState(() => _passengers.remove(passenger)),
      ),
    );
  }

  void _proceedToPay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserIdSheet(
        recentIds: const [],
        onProceed: (id) {
          Navigator.pop(context);
          setState(() => _userId = id);
          _submitPayment();
        },
      ),
    );
  }

  void _submitPayment() async {
    if (_passengers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please add at least one passenger'),
        backgroundColor: _kOrange,
      ));
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final booking = TrainBookingModel(
      bookingId: 'BK${DateTime.now().millisecondsSinceEpoch}',
      pnr: _generatePnr(),
      train: widget.train,
      selectedFare: widget.selectedFare,
      boardingStation: _boardingStation,
      query: widget.query,
      travellers: _passengers
          .map((p) => TravellerInfo(
                name: p.name,
                age: int.tryParse(p.age) ?? 0,
                gender: _genderCode(p.gender),
              ))
          .toList(),
      bookingDate: DateTime.now(),
      status: 'CONFIRMED',
      totalAmount: widget.selectedFare.totalFare * _passengers.length,
    );

    TrainBookingService.instance.saveBooking(booking);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => TrainTicketScreen(booking: booking)),
    );
  }

  String _generatePnr() {
    final n = DateTime.now().millisecondsSinceEpoch % 10000000000;
    return n.toString().padLeft(10, '0');
  }

  String _genderCode(String gender) {
    switch (gender) {
      case 'Female': return 'F';
      case 'Other':  return 'T';
      default:       return 'M';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: _kPageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _kTextDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.train.number} ${widget.train.name}',
              style: const TextStyle(
                  color: _kTextDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w700),
            ),
            Text(
              '${widget.selectedFare.classCode} • TQ • ${_fmtDate(widget.query.travelDate)}',
              style: const TextStyle(
                  color: Color(0xFF9AA4B5), fontSize: 11),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 90 + bottomPad),
            children: [
              _Section(
                title: 'Your User ID',
                child: _UserIdSection(
                  userId: _userId,
                  linked: _userLinked,
                  onLinkNow: () => setState(() => _userLinked = false),
                  onChanged: (v) => setState(() => _userId = v),
                ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Boarding Station',
                child: _BoardingStationPicker(
                  stations: widget.train.boardingStations,
                  selected: _boardingStation,
                  onChanged: (v) => setState(() => _boardingStation = v),
                  toStation: _shortCode(widget.train.toStation),
                ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Select Passengers',
                trailing: Text(
                  '${_passengers.length}/4 Selected',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF6B7A99)),
                ),
                child: _PassengersSection(
                  passengers: _passengers,
                  onAddPassenger: _addPassenger,
                  onAddFromMasterlist: _openMasterlist,
                  onEdit: (i) => _openEditSheet(_passengers[i]),
                  onViewAll: () {},
                ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Contact Details',
                child: _ContactSection(
                  mobile: _mobile,
                  email: _email,
                  onMobileChanged: (v) => setState(() => _mobile = v),
                  onEmailChanged: (v) => setState(() => _email = v),
                ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'State',
                titleSuffix: const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(Icons.info_outline,
                      size: 14, color: Color(0xFF9AA4B5)),
                ),
                child: _StateDropdown(
                  states: _indianStates,
                  selected: _selectedState,
                  onChanged: (v) => setState(() => _selectedState = v),
                ),
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Options',
                child: _OptionsSection(
                  travelInsurance: _travelInsurance,
                  autoUpgradation: _autoUpgradation,
                  onInsuranceChanged: (v) =>
                      setState(() => _travelInsurance = v),
                  onUpgradationChanged: (v) =>
                      setState(() => _autoUpgradation = v),
                ),
              ),
              const SizedBox(height: 12),
              _TermsRow(),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Fare may change due to dynamic pricing by the railways',
                  style: TextStyle(
                      fontSize: 11, color: Color(0xFF9AA4B5)),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding:
                  EdgeInsets.fromLTRB(14, 10, 14, 10 + bottomPad),
              decoration: BoxDecoration(
                color: _kPageBg,
                border: const Border(
                    top: BorderSide(color: _kCardBorder, width: 1.2)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -3))
                ],
              ),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _proceedToPay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Text('Proceed To Pay',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _shortCode(String station) {
    final match = RegExp(r'\(([^)]+)\)').firstMatch(station);
    return match != null ? match.group(1)! : station.substring(0, 3);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Masterlist Bottom Sheet  ← UPDATED with delete functionality
// ─────────────────────────────────────────────────────────────────────────────
class _MasterlistSheet extends StatefulWidget {
  const _MasterlistSheet({
    required this.masterlist,
    required this.maxSelect,
    required this.onConfirm,
    required this.onMasterlistChanged, // ← NEW
  });
  final List<TrainTraveller> masterlist;
  final int maxSelect;
  final void Function(List<TrainTraveller>) onConfirm;
  final VoidCallback onMasterlistChanged; // ← NEW

  @override
  State<_MasterlistSheet> createState() => _MasterlistSheetState();
}

class _MasterlistSheetState extends State<_MasterlistSheet> {
  final Set<int> _selected = {};

  // ── Live copy so UI rebuilds after delete without closing the sheet ───────
  late List<TrainTraveller> _list;

  @override
  void initState() {
    super.initState();
    _list = List.of(widget.masterlist);
  }

  void _toggle(TrainTraveller t) {
    setState(() {
      if (_selected.contains(t.id)) {
        _selected.remove(t.id);
      } else {
        if (_selected.length >= widget.maxSelect) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'You can add at most ${widget.maxSelect} more passenger(s)'),
            backgroundColor: _kOrange,
          ));
          return;
        }
        _selected.add(t.id);
      }
    });
  }

  // ── Delete passenger permanently ─────────────────────────────────────────
  void _confirmDelete(TrainTraveller t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Passenger',
          style: TextStyle(fontWeight: FontWeight.w700, color: _kTextDark),
        ),
        content: Text(
          'Remove "${t.fullName}" from your masterlist permanently?',
          style: const TextStyle(color: Color(0xFF6B7A99)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF9AA4B5))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              setState(() {
                // 1. Remove from singleton (survives for app lifetime)
                TrainMasterlistService.instance.delete(t.id);
                // 2. Remove from local sheet list (rebuilds UI immediately)
                _list.removeWhere((p) => p.id == t.id);
                // 3. Deselect if it was selected
                _selected.remove(t.id);
              });
              // 4. Notify parent screen to rebuild if needed
              widget.onMasterlistChanged();
            },
            child: const Text('Delete',
                style: TextStyle(
                    color: Color(0xFFC62828),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _confirm() {
    final chosen = _list.where((t) => _selected.contains(t.id)).toList();
    Navigator.pop(context);
    widget.onConfirm(chosen);
  }

  String _berthCode(String pref) {
    switch (pref.toLowerCase()) {
      case 'lower':      return 'LB';
      case 'middle':     return 'MB';
      case 'upper':      return 'UB';
      case 'side lower': return 'SL';
      case 'side upper': return 'SU';
      default:           return 'NC';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // drag handle
          const SizedBox(height: 10),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 14),

          // header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.people_alt_outlined,
                    color: _kOrange, size: 22),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Passenger List',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _kTextDark)),
                ),
                Text(
                  '${_selected.length}/${widget.maxSelect} selected',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF9AA4B5)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),

          // passenger tiles
          if (_list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No saved passengers found.',
                  style: TextStyle(color: Colors.grey)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _list.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (_, i) {
                final t = _list[i];
                final isSelected = _selected.contains(t.id);
                final genderShort = t.gender.isNotEmpty
                    ? t.gender[0].toUpperCase()
                    : '?';
                final subtitle =
                    '${t.age}Y • $genderShort • ${_berthCode(t.berthPreference)} • ${t.foodPreference}';

                return InkWell(
                  onTap: () => _toggle(t),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        // checkbox circle
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 22, height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? _kOrange
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? _kOrange
                                  : Colors.grey.shade400,
                              width: isSelected ? 0 : 2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check,
                                  size: 14, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 14),

                        // name + subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.fullName.toUpperCase(),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: _kTextDark),
                              ),
                              const SizedBox(height: 3),
                              Text(subtitle,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF9AA4B5))),
                            ],
                          ),
                        ),

                        // ── Selected badge OR Delete icon ─────────────────
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _kOrangeSoft,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: _kOrange, width: 1),
                            ),
                            child: const Text('Selected',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _kOrange)),
                          )
                        else
                          // ↓ DELETE button — only shown when not selected
                          GestureDetector(
                            onTap: () => _confirmDelete(t),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: const Color(0xFFEF9A9A),
                                    width: 1),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.delete_outline,
                                      size: 14,
                                      color: Color(0xFFC62828)),
                                  SizedBox(width: 4),
                                  Text('Delete',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFC62828))),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 12),

          // confirm button
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _selected.isEmpty ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kOrange,
                  disabledBackgroundColor: _kOrange.withOpacity(0.4),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _selected.isEmpty
                      ? 'Select Passenger'
                      : 'Add ${_selected.length} Passenger${_selected.length > 1 ? 's' : ''}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Edit Passenger Sheet  (unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _EditPassengerSheet extends StatefulWidget {
  const _EditPassengerSheet({
    required this.passenger,
    required this.isNew,
    required this.onSave,
    this.onDelete,
  });
  final _Passenger passenger;
  final bool isNew;
  final ValueChanged<_Passenger> onSave;
  final VoidCallback? onDelete;

  @override
  State<_EditPassengerSheet> createState() => _EditPassengerSheetState();
}

class _EditPassengerSheetState extends State<_EditPassengerSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  late String _gender, _berth, _food;

  static const _genders = ['Male', 'Female', 'Other'];
  static const _berths = [
    'No Preference', 'Lower', 'Middle', 'Upper',
    'Side Lower', 'Side Upper'
  ];
  static const _foods = ['Veg', 'Non-Veg'];

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.passenger.name);
    _ageCtrl  = TextEditingController(text: widget.passenger.age);
    _gender   = widget.passenger.gender.isEmpty
        ? 'Male'
        : widget.passenger.gender;
    _berth = widget.passenger.berth;
    _food  = widget.passenger.foodPreference;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    widget.onSave(_Passenger(
      name: _nameCtrl.text.trim(),
      gender: _gender,
      age: _ageCtrl.text.trim(),
      berth: _berth,
      foodPreference: _food,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad   = MediaQuery.of(context).padding.bottom;
    final keyboardPad = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + bottomPad + keyboardPad),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.isNew ? 'Add Passenger' : 'Edit Passenger',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _kTextDark),
                    ),
                  ),
                  if (!widget.isNew && widget.onDelete != null)
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        widget.onDelete!();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Remove',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFC62828))),
                      ),
                    ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32, height: 32,
                      decoration: const BoxDecoration(
                          color: Color(0xFFF0F0F0),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          size: 18, color: _kTextDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _FieldLabel('Full Name'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration('Enter full name'),
                style: const TextStyle(color: _kTextDark),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Name is required'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Age'),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: _inputDecoration('Age'),
                          style: const TextStyle(color: _kTextDark),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Required';
                            }
                            final age = int.tryParse(v);
                            if (age == null || age < 1 || age > 125) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Gender'),
                        const SizedBox(height: 6),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFFDDDDDD)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _gender,
                              isExpanded: true,
                              items: _genders
                                  .map((g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(g,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: _kTextDark))))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _gender = v);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _FieldLabel('Berth Preference'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _berths.map((b) {
                  final sel = _berth == b;
                  return GestureDetector(
                    onTap: () => setState(() => _berth = b),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? _kOrangeSoft : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel ? _kOrange : const Color(0xFFDDDDDD),
                          width: 1.5,
                        ),
                      ),
                      child: Text(b,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: sel
                                  ? _kOrange
                                  : const Color(0xFF6B7A99))),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              _FieldLabel('Food Preference'),
              const SizedBox(height: 8),
              Row(
                children: _foods.map((f) {
                  final sel = _food == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _food = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? _kOrangeSoft : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? _kOrange : const Color(0xFFDDDDDD),
                            width: 1.5,
                          ),
                        ),
                        child: Text(f,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: sel
                                    ? _kOrange
                                    : const Color(0xFF6B7A99))),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    widget.isNew ? 'Add Passenger' : 'Save Changes',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF6B7A99)));
}

InputDecoration _inputDecoration(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA4B5)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _kOrange, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.5),
      ),
    );

// ─────────────────────────────────────────────────────────────────────────────
// User ID Sheet  (unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _UserIdSheet extends StatefulWidget {
  const _UserIdSheet({required this.recentIds, required this.onProceed});
  final List<String> recentIds;
  final ValueChanged<String> onProceed;

  @override
  State<_UserIdSheet> createState() => _UserIdSheetState();
}

class _UserIdSheetState extends State<_UserIdSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Change your User ID',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _kTextDark)),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32, height: 32,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF0F0F0), shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 18, color: _kTextDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _ctrl,
            autofocus: true,
            style: const TextStyle(fontSize: 15, color: _kTextDark),
            decoration: InputDecoration(
              labelText: 'User ID',
              labelStyle: const TextStyle(color: _kOrange),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _kOrange, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _kOrange, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 6),
          const Text('User ID is case sensitive',
              style: TextStyle(fontSize: 12, color: Color(0xFF9AA4B5))),
          if (widget.recentIds.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Recently used',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _kTextDark)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: widget.recentIds
                  .map((id) => GestureDetector(
                        onTap: () => setState(() => _ctrl.text = id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _kOrange, width: 1.5),
                          ),
                          child: Text(id,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _kOrange)),
                        ),
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => widget.onProceed(_ctrl.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kOrange,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Proceed',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {},
                child: const Text('Forgot User ID?',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _kOrange)),
              ),
              GestureDetector(
                onTap: () {},
                child: const Text('Forgot Password',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _kOrange)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(child: Divider(color: Color(0xFFDDDDDD))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('OR',
                    style:
                        TextStyle(fontSize: 12, color: Color(0xFF9AA4B5))),
              ),
              Expanded(child: Divider(color: Color(0xFFDDDDDD))),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13),
                children: [
                  const TextSpan(
                      text: "Don't have a user ID?  ",
                      style: TextStyle(color: _kTextDark)),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () {},
                      child: const Text('Create User ID',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _kOrange)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// User ID Section  (unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _UserIdSection extends StatelessWidget {
  const _UserIdSection({
    required this.userId,
    required this.linked,
    required this.onLinkNow,
    required this.onChanged,
  });
  final String userId;
  final bool linked;
  final VoidCallback onLinkNow;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDDDDDD)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: linked ? _kOrangeSoft : const Color(0xFFFFF3E0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  linked
                      ? Icons.check_circle
                      : Icons.warning_amber_rounded,
                  color: _kOrange, size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  userId.isEmpty ? 'Select User ID' : userId,
                  style: TextStyle(
                      fontSize: 14,
                      color: userId.isEmpty
                          ? const Color(0xFF9AA4B5)
                          : _kTextDark),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down,
                  color: Color(0xFF9AA4B5)),
            ],
          ),
        ),
        if (!linked) ...[
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFE082)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Aadhaar linking is mandatory to book Tatkal ticket',
                    style: TextStyle(fontSize: 13, color: Color(0xFF795548)),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onLinkNow,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _kOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Link Now',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Boarding Station Picker  (unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _BoardingStationPicker extends StatelessWidget {
  const _BoardingStationPicker({
    required this.stations,
    required this.selected,
    required this.onChanged,
    required this.toStation,
  });
  final List<String> stations;
  final String selected;
  final ValueChanged<String> onChanged;
  final String toStation;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDDDDDD)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selected,
                    hint: const Text('Boarding Details'),
                    isExpanded: true,
                    icon: const SizedBox.shrink(),
                    items: stations
                        .map((s) => DropdownMenuItem<String>(
                              value: s,
                              child: Text(s,
                                  style: const TextStyle(
                                      fontSize: 14, color: _kTextDark),
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onChanged(v);
                    },
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const Text('Change',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _kOrange)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline,
                  size: 16, color: Color(0xFF795548)),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF795548)),
                    children: [
                      const TextSpan(
                          text: 'You are booking this train between\n'),
                      TextSpan(
                        text: '($selected)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' to ($toStation-...Junction)'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Passengers Section  (unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _PassengersSection extends StatelessWidget {
  const _PassengersSection({
    required this.passengers,
    required this.onAddPassenger,
    required this.onAddFromMasterlist,
    required this.onEdit,
    required this.onViewAll,
  });
  final List<_Passenger> passengers;
  final VoidCallback onAddPassenger;
  final VoidCallback onAddFromMasterlist;
  final ValueChanged<int> onEdit;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...passengers.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PassengerRow(
                passenger: e.value,
                isSelected: true,
                onEdit: () => onEdit(e.key),
              ),
            )),
        if (passengers.isNotEmpty)
          const Divider(height: 16, color: Color(0xFFEEEEEE)),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: onAddPassenger,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _kOrangeSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kOrange, width: 1),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 16, color: _kOrange),
                      SizedBox(width: 4),
                      Text('Add New',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _kOrange)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: onAddFromMasterlist,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kOrange, width: 1),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_alt_outlined,
                          size: 16, color: _kOrange),
                      SizedBox(width: 4),
                      Text('Masterlist',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _kOrange)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PassengerRow extends StatelessWidget {
  const _PassengerRow({
    required this.passenger,
    required this.isSelected,
    required this.onEdit,
  });
  final _Passenger passenger;
  final bool isSelected;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            color: isSelected ? _kOrange : Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
                color: isSelected ? _kOrange : const Color(0xFFDDDDDD),
                width: 1.5),
          ),
          child: isSelected
              ? const Icon(Icons.check, color: Colors.white, size: 14)
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                passenger.name.isEmpty ? 'New Passenger' : passenger.name,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _kTextDark),
              ),
              Text(
                '${passenger.gender} • ${passenger.age} • ${passenger.berth}',
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF9AA4B5)),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onEdit,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _kOrangeSoft,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _kOrange, width: 1),
            ),
            child: const Text('Edit',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _kOrange)),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contact / State / Options / Terms / Section  (all unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _ContactSection extends StatelessWidget {
  const _ContactSection({
    required this.mobile,
    required this.email,
    required this.onMobileChanged,
    required this.onEmailChanged,
  });
  final String mobile, email;
  final ValueChanged<String> onMobileChanged, onEmailChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDDDDDD)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            children: [
              Icon(Icons.email_outlined, size: 18, color: Color(0xFF9AA4B5)),
              SizedBox(width: 10),
              Text('Your booking details will be sent here',
                  style:
                      TextStyle(fontSize: 13, color: Color(0xFF9AA4B5))),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDDDDDD)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 16),
                decoration: const BoxDecoration(
                    border: Border(
                        right:
                            BorderSide(color: Color(0xFFDDDDDD)))),
                child: const Text('+91',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _kTextDark)),
              ),
              Expanded(
                child: TextFormField(
                  initialValue: mobile,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12),
                    hintText: 'Mobile Number',
                    hintStyle: TextStyle(color: Color(0xFF9AA4B5)),
                  ),
                  style:
                      const TextStyle(fontSize: 14, color: _kTextDark),
                  onChanged: onMobileChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: _kOrange, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextFormField(
            initialValue: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              labelText: 'Email',
              labelStyle: TextStyle(color: _kOrange),
              floatingLabelBehavior: FloatingLabelBehavior.always,
            ),
            style: const TextStyle(fontSize: 14, color: _kTextDark),
            onChanged: onEmailChanged,
          ),
        ),
      ],
    );
  }
}

class _StateDropdown extends StatelessWidget {
  const _StateDropdown({
    required this.states,
    required this.selected,
    required this.onChanged,
  });
  final List<String> states;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFDDDDDD)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          items: states
              .map((s) => DropdownMenuItem<String>(
                    value: s,
                    child: Text(s,
                        style: const TextStyle(
                            fontSize: 14, color: _kTextDark)),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _OptionsSection extends StatelessWidget {
  const _OptionsSection({
    required this.travelInsurance,
    required this.autoUpgradation,
    required this.onInsuranceChanged,
    required this.onUpgradationChanged,
  });
  final bool travelInsurance, autoUpgradation;
  final ValueChanged<bool> onInsuranceChanged, onUpgradationChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CheckRow(
          value: travelInsurance,
          label:
              'Do you want to take Travel Insurance (₹0.45/person)?',
          onChanged: onInsuranceChanged,
        ),
        const SizedBox(height: 10),
        _CheckRow(
          value: autoUpgradation,
          label: 'Consider for auto upgradation',
          onChanged: onUpgradationChanged,
        ),
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.value,
    required this.label,
    required this.onChanged,
  });
  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Container(
            width: 22, height: 22,
            decoration: BoxDecoration(
              color: value ? _kOrange : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                  color: value ? _kOrange : const Color(0xFFDDDDDD),
                  width: 1.5),
            ),
            child: value
                ? const Icon(Icons.check, color: Colors.white, size: 14)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: _kTextDark)),
          ),
        ],
      ),
    );
  }
}

class _TermsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kCardBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0AFF8C42),
              blurRadius: 8,
              offset: Offset(0, 3))
        ],
      ),
      child: RichText(
        text: const TextSpan(
          style: TextStyle(fontSize: 12, color: Color(0xFF6B7A99)),
          children: [
            TextSpan(
                text:
                    "By clicking on 'Proceed to Pay', I confirm that I have read, understood and agree with the "),
            TextSpan(
                text: 'Cancellation & Refund Policy',
                style: TextStyle(
                    color: _kOrange, fontWeight: FontWeight.w600)),
            TextSpan(text: ', '),
            TextSpan(
                text: 'Privacy Policy',
                style: TextStyle(
                    color: _kOrange, fontWeight: FontWeight.w600)),
            TextSpan(text: ' and '),
            TextSpan(
                text: 'Terms of use.',
                style: TextStyle(
                    color: _kOrange, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.trailing,
    this.titleSuffix,
  });
  final String title;
  final Widget child;
  final Widget? trailing, titleSuffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kCardBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0AFF8C42),
              blurRadius: 8,
              offset: Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _kTextDark)),
              if (titleSuffix != null) titleSuffix!,
              if (trailing != null) ...[const Spacer(), trailing!],
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

String _fmtDate(DateTime d) {
  const m = [
    'Jan','Feb','Mar','Apr','May','Jun',
    'Jul','Aug','Sep','Oct','Nov','Dec'
  ];
  const w = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  return '${d.day} ${m[d.month - 1]}, ${w[d.weekday - 1]}';
}