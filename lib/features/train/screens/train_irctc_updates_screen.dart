import 'package:flutter/material.dart';

// Warm background matching booking / hero screens
const _kBg = Color(0xFFFFF7F2);
const _kOrange = Color(0xFFFF8C42);

class TrainIrctcUpdatesScreen extends StatefulWidget {
  const TrainIrctcUpdatesScreen({super.key});

  @override
  State<TrainIrctcUpdatesScreen> createState() =>
      _IrctcUpdatesScreenState();
}

class _IrctcUpdatesScreenState extends State<TrainIrctcUpdatesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  final _specialTrains = [
    {
      'name': 'Mfp Summer Spl',
      'number': '05220',
      'from': 'Anand Vihar Trm (ANVT)',
      'to': 'Muzaffarpur Jn (MFP)',
      'period': 'Apr 04, 2026 - Jun 27, 2026',
      'tag': 'Special Train'
    },
    {
      'name': 'Anvt Rnc Spl',
      'number': '02878',
      'from': 'Anand Vihar Trm (ANVT)',
      'to': 'Ranchi (RNC)',
      'period': 'Apr 05, 2026 - Jun 28, 2026',
      'tag': 'Special Train'
    },
    {
      'name': 'Dli Dhn Sum Spl',
      'number': '03310',
      'from': 'Delhi (DLI)',
      'to': 'Dhanbad Jn (DHN)',
      'period': 'Apr 05, 2026 - Jul 01, 2026',
      'tag': 'Special Train'
    },
    {
      'name': 'Chalukya Express',
      'number': '11006',
      'from': 'Puducherry (PDY)',
      'to': 'Dadar (DR)',
      'period': 'Apr 05, 2026 - Jul 01, 2026',
      'tag': 'New Train'
    },
    {
      'name': 'Onr Uam Special',
      'number': '06185',
      'from': 'Coonoor (ONR)',
      'to': 'Udagamandalam (UAM)',
      'period': 'Apr 06, 2026 - Jun 29, 2026',
      'tag': 'Special Train'
    },
    {
      'name': 'Summer Special Express',
      'number': '04412',
      'from': 'Bareilly (BE)',
      'to': 'Lucknow (LKO)',
      'period': 'May 01, 2026 - Jun 30, 2026',
      'tag': 'Special Train'
    },
  ];

  final _cancelledTrains = [
    {
      'name': 'Shatabdi Express',
      'number': '12001',
      'from': 'New Delhi (NDLS)',
      'to': 'Bhopal Jn (BPL)',
      'period': 'May 02, 2026 - May 10, 2026',
      'tag': 'Cancelled'
    },
    {
      'name': 'Intercity Express',
      'number': '12155',
      'from': 'Mumbai CST (CSTM)',
      'to': 'Pune Jn (PUNE)',
      'period': 'May 03, 2026 - May 05, 2026',
      'tag': 'Cancelled'
    },
    {
      'name': 'Jan Shatabdi',
      'number': '12055',
      'from': 'New Delhi (NDLS)',
      'to': 'Dehradun (DDN)',
      'period': 'May 04, 2026',
      'tag': 'Cancelled'
    },
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── Warm background (matches image 4 & 5) ──────────────────────
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'IRCTC Updates',
          style: TextStyle(
              color: Color(0xFF1A2340),
              fontSize: 16,
              fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: _kOrange,
          labelColor: _kOrange,
          unselectedLabelColor: const Color(0xFF6B7A99),
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'New & Special Trains'),
            Tab(text: 'Cancelled Trains'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _TrainList(trains: _specialTrains),
          _TrainList(trains: _cancelledTrains, isCancelled: true),
        ],
      ),
    );
  }
}

// ── List ──────────────────────────────────────────────────────────────────────
class _TrainList extends StatelessWidget {
  const _TrainList({required this.trains, this.isCancelled = false});
  final List<Map<String, String>> trains;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      itemCount: trains.length,
      itemBuilder: (_, i) =>
          _IrctcTrainCard(train: trains[i], isCancelled: isCancelled),
    );
  }
}

// ── Card ──────────────────────────────────────────────────────────────────────
class _IrctcTrainCard extends StatelessWidget {
  const _IrctcTrainCard(
      {required this.train, this.isCancelled = false});
  final Map<String, String> train;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    final tagColor = isCancelled
        ? const Color(0xFFFF4D4D)
        : train['tag'] == 'New Train'
            ? const Color(0xFF6B7A99)
            : _kOrange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // ── White card on warm background (matches image 4 & 5) ──────
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFE0CC), width: 1),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08FF8C42),
              blurRadius: 8,
              offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${train['name']} ',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2340)),
                      ),
                      TextSpan(
                        text: '(#${train['number']})',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF6B7A99)),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  train['tag']!,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: tagColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── From → To ─────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                  child: Text(train['from']!,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A2340)))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: List.generate(
                    8,
                    (_) => Container(
                        width: 4,
                        height: 1.5,
                        margin:
                            const EdgeInsets.symmetric(horizontal: 1),
                        color: const Color(0xFFCCCCCC)),
                  ),
                ),
              ),
              Expanded(
                child: Text(train['to']!,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A2340))),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Period ────────────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 13, color: Color(0xFF9AA4B5)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  isCancelled
                      ? 'Cancelled: ${train['period']}'
                      : 'Running period:  ${train['period']}',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF6B7A99)),
                ),
              ),
            ],
          ),

          if (!isCancelled) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF0E8E0)),
            const SizedBox(height: 10),
            Row(
              children: [
                _ActionBtn(
                  label: 'View Availability',
                  onTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(
                          content: Text('Checking availability...'))),
                ),
                const Spacer(),
                _ActionBtn(
                  label: 'View Route',
                  onTap: () => ScaffoldMessenger.of(context)
                      .showSnackBar(
                          const SnackBar(content: Text('Loading route...'))),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _kOrange)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward,
              size: 14, color: _kOrange),
        ],
      ),
    );
  }
}