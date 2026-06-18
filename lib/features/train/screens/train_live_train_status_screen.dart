import 'package:flutter/material.dart';

class TrainLiveTrainStatusScreen extends StatefulWidget {
  const TrainLiveTrainStatusScreen({super.key});

  @override
  State<TrainLiveTrainStatusScreen> createState() =>
      _LiveTrainStatusScreenState();
}

class _LiveTrainStatusScreenState extends State<TrainLiveTrainStatusScreen> {
  final _ctrl = TextEditingController();
  bool _searched = false;

  final _stations = [
    {
      'station': 'New Delhi (NDLS)',
      'arrival': 'Source',
      'departure': '06:10',
      'status': 'Departed',
      'delay': '0'
    },
    {
      'station': 'Mathura Jn (MTJ)',
      'arrival': '08:05',
      'departure': '08:10',
      'status': 'Departed',
      'delay': '0'
    },
    {
      'station': 'Agra Cantt (AGC)',
      'arrival': '09:45',
      'departure': '09:50',
      'status': 'Departed',
      'delay': '5'
    },
    {
      'station': 'Gwalior (GWL)',
      'arrival': '11:15',
      'departure': '11:20',
      'status': 'Arriving',
      'delay': '5'
    },
    {
      'station': 'Jhansi Jn (JHS)',
      'arrival': '12:40',
      'departure': '12:45',
      'status': 'Scheduled',
      'delay': '0'
    },
    {
      'station': 'Bhopal Jn (BPL)',
      'arrival': '15:30',
      'departure': '15:35',
      'status': 'Scheduled',
      'delay': '0'
    },
    {
      'station': 'Mumbai Central (BCT)',
      'arrival': '08:00+1',
      'departure': 'Destination',
      'status': 'Scheduled',
      'delay': '0'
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
        title: const Text('Check Live Train Status',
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
                const Text('TRAIN NAME / NUMBER',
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
                    hintText: 'Select',
                    hintStyle: TextStyle(
                        fontSize: 22,
                        color: Color(0xFFCCCCCC),
                        fontWeight: FontWeight.w400),
                    border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFDDE6F8))),
                    enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFDDE6F8))),
                    focusedBorder: UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: Color(0xFFFF8C42), width: 2)),
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 20),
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
                    child: const Text('CHECK STATUS',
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
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_ctrl.text,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2340))),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: Color(0xFF4CAF50)),
                      SizedBox(width: 6),
                      Text('Running on time',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF4CAF50),
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._stations.asMap().entries.map((e) {
                    final i = e.key;
                    final s = e.value;
                    final isDeparted = s['status'] == 'Departed';
                    final isArriving = s['status'] == 'Arriving';

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: isDeparted
                                    ? const Color(0xFFFF8C42)
                                    : isArriving
                                        ? const Color(0xFF4CAF50)
                                        : const Color(0xFFDDE6F8),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: isDeparted
                                        ? const Color(0xFFFF8C42)
                                        : isArriving
                                            ? const Color(0xFF4CAF50)
                                            : const Color(0xFF9AA4B5),
                                    width: 2),
                              ),
                            ),
                            if (i != _stations.length - 1)
                              // FIX: withOpacity → withValues
                              Container(
                                  width: 2,
                                  height: 48,
                                  color: isDeparted
                                      ? const Color(0xFFFF8C42)
                                          .withValues(alpha: 0.3)
                                      : const Color(0xFFDDE6F8)),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(s['station']!,
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isDeparted || isArriving
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                          color: const Color(0xFF1A2340))),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      s['arrival'] == 'Source'
                                          ? s['departure']!
                                          : s['arrival']!,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF1A2340)),
                                    ),
                                    if (s['status'] != 'Scheduled')
                                      // FIX: withOpacity → withValues (both)
                                      Container(
                                        margin: const EdgeInsets.only(top: 2),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: isArriving
                                              ? const Color(0xFF4CAF50)
                                                  .withValues(alpha: 0.1)
                                              : const Color(0xFFFF8C42)
                                                  .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          s['status']!,
                                          style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                              color: isArriving
                                                  ? const Color(0xFF4CAF50)
                                                  : const Color(0xFFFF8C42)),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
