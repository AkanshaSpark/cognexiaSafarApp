import 'package:flutter/material.dart';

class TrainLiveStationScreen extends StatefulWidget {
  const TrainLiveStationScreen({super.key});

  @override
  State<TrainLiveStationScreen> createState() => _LiveStationScreenState();
}

class _LiveStationScreenState extends State<TrainLiveStationScreen> {
  final _ctrl = TextEditingController();
  bool _searched = false;

  final _arrivals = [
    {
      'number': '12951',
      'name': 'Mumbai Rajdhani',
      'platform': '1',
      'eta': '06:10',
      'status': 'On Time',
      'from': 'New Delhi'
    },
    {
      'number': '12301',
      'name': 'Howrah Rajdhani',
      'platform': '3',
      'eta': '08:45',
      'status': 'Delayed 15 min',
      'from': 'Howrah'
    },
    {
      'number': '22691',
      'name': 'Rajdhani Express',
      'platform': '5',
      'eta': '10:20',
      'status': 'On Time',
      'from': 'Bengaluru'
    },
    {
      'number': '12259',
      'name': 'Duronto Express',
      'platform': '2',
      'eta': '12:35',
      'status': 'Delayed 30 min',
      'from': 'Sealdah'
    },
  ];

  void _search() {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() => _searched = true);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Live Station',
            style: TextStyle(
                color: Color(0xFF1A2340),
                fontSize: 16,
                fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('STATION NAME / CODE',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9AA4B5),
                        letterSpacing: 0.8)),
                const SizedBox(height: 8),
                TextField(
                  controller: _ctrl,
                  onSubmitted: (_) => _search(),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A2340)),
                  decoration: const InputDecoration(
                    hintText: 'Tap to enter Station Name/Code',
                    hintStyle: TextStyle(
                        fontSize: 17,
                        color: Color(0xFFCCCCCC),
                        fontWeight: FontWeight.w400),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const Divider(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _search,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8C42),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text('SEARCH',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
          if (_searched) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.sensors, color: Color(0xFF4CAF50), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Trains at ${_ctrl.text.toUpperCase()}',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A2340)),
                  ),
                ],
              ),
            ),
            ..._arrivals.map((t) => _ArrivalCard(train: t)),
          ],
        ],
      ),
    );
  }
}

class _ArrivalCard extends StatelessWidget {
  const _ArrivalCard({required this.train});
  final Map<String, String> train;

  @override
  Widget build(BuildContext context) {
    final isOnTime = train['status'] == 'On Time';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          // Platform Circle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('PF',
                    style: TextStyle(
                        fontSize: 8,
                        color: Color(0xFFFF8C42),
                        fontWeight: FontWeight.w600)),
                Text(train['platform']!,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFF8C42))),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${train['name']} (${train['number']})',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A2340))),
                const SizedBox(height: 3),
                Text('From ${train['from']}',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9AA4B5))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(train['eta']!,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A2340))),
              const SizedBox(height: 3),
              // FIX: withOpacity → withValues (both occurrences)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isOnTime
                      ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
                      : const Color(0xFFFF8C42).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  train['status']!,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isOnTime
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFF8C42)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
