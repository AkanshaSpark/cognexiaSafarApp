import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _kBg = Color(0xFFFFF6F0);
const _kOrange = Color(0xFFFF8C42);

class TrainPnrStatusScreen extends StatefulWidget {
  const TrainPnrStatusScreen({super.key});

  @override
  State<TrainPnrStatusScreen> createState() => _TrainPnrStatusScreenState();
}

class _TrainPnrStatusScreenState extends State<TrainPnrStatusScreen> {
  final _ctrl = TextEditingController();
  String _error = '';
  bool _searched = false;
  bool _focused = false;

  void _check() {
    final pnr = _ctrl.text.trim();
    if (pnr.isEmpty || pnr.length != 10 || !RegExp(r'^\d+$').hasMatch(pnr)) {
      setState(() => _error = 'Please enter a valid 10-digit PNR number');
      return;
    }
    setState(() {
      _error = '';
      _searched = true;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A2E), size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Check PNR Status',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Input Card ──────────────────────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _focused
                    ? _kOrange.withValues(alpha: 0.5)
                    : const Color(0xFFFFE0CC),
                width: _focused ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _focused
                      ? _kOrange.withValues(alpha: 0.12)
                      : const Color(0x0AFF8C42),
                  blurRadius: _focused ? 16 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon + label row
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.confirmation_number_outlined,
                        color: _kOrange,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PNR NUMBER',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9AA4B5),
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          '10-digit number on your ticket',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFBBBBBB),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Text field
                Focus(
                  onFocusChange: (f) => setState(() => _focused = f),
                  child: TextField(
                    controller: _ctrl,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSubmitted: (_) => _check(),
                    onChanged: (_) {
                      if (_error.isNotEmpty) setState(() => _error = '');
                      if (_searched) setState(() => _searched = false);
                    },
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2340),
                      letterSpacing: 3,
                    ),
                    decoration: InputDecoration(
                      hintText: '• • • • • • • • • •',
                      hintStyle: TextStyle(
                        fontSize: 22,
                        color: Colors.grey.shade300,
                        letterSpacing: 4,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      counterText: '',
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const Divider(height: 20, color: Color(0xFFEEEEEE)),

                // Error text
                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          _error,
                          style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),

                // Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _check,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kOrange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'CHECK PNR STATUS',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Result Card ─────────────────────────────────────────────────
          if (_searched) ...[
            const SizedBox(height: 16),
            _PnrResultCard(pnr: _ctrl.text.trim()),
          ],

          // ── Info tip ────────────────────────────────────────────────────
          if (!_searched) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFE0CC)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WHERE TO FIND YOUR PNR?',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _kOrange,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...[
                    (Icons.receipt_long_outlined, 'Top-left of your train ticket'),
                    (Icons.sms_outlined, 'Booking confirmation SMS'),
                    (Icons.email_outlined, 'Booking confirmation email'),
                    (Icons.language_outlined, 'IRCTC website / app under "My Bookings"'),
                  ].map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1E8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(e.$1, color: _kOrange, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              e.$2,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF4A4A4A),
                              ),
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
        ],
      ),
    );
  }
}

// ── PNR Result Card ───────────────────────────────────────────────────────────
class _PnrResultCard extends StatelessWidget {
  const _PnrResultCard({required this.pnr});
  final String pnr;

  // Mock data — replace with real API later
  static const _passengers = [
    {'seat': 'S4 / 32', 'status': 'CNF', 'coach': 'Sleeper'},
    {'seat': 'S4 / 33', 'status': 'CNF', 'coach': 'Sleeper'},
    {'seat': 'WL/12', 'status': 'WL', 'coach': '-'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE0CC)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0AFF8C42),
              blurRadius: 10,
              offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E8),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.train_rounded, color: _kOrange, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PNR: $pnr',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2340),
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        '12951 • Mumbai Rajdhani',
                        style: TextStyle(
                            fontSize: 12, color: Color(0xFF6B7A99)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Journey info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoRow(label: 'From', value: 'New Delhi (NDLS)'),
                _InfoRow(label: 'To', value: 'Mumbai Central (BCT)'),
                _InfoRow(label: 'Date', value: '25 May 2026'),
                _InfoRow(label: 'Class', value: 'Sleeper (SL)'),
                const Divider(height: 20, color: Color(0xFFF0E8E0)),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'PASSENGER STATUS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _kOrange,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ..._passengers.map((p) => _PassengerRow(data: p)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF9AA4B5))),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A2340),
            ),
          ),
        ],
      ),
    );
  }
}

class _PassengerRow extends StatelessWidget {
  const _PassengerRow({required this.data});
  final Map<String, String> data;

  @override
  Widget build(BuildContext context) {
    final isConfirmed = data['status'] == 'CNF';
    final statusColor =
        isConfirmed ? const Color(0xFF4CAF50) : const Color(0xFFFF8C42);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6F0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFE0CC)),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline,
              color: Color(0xFF9AA4B5), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Seat: ${data['seat']}  •  ${data['coach']}',
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF1A2340)),
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              data['status']!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}