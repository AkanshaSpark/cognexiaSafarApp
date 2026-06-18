import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/train/models/train_model.dart';

class TrainDetailHeader extends StatelessWidget {
  const TrainDetailHeader({
    super.key,
    required this.train,
    required this.selectedClass,
    required this.boardingStation,
    required this.onBoardingChanged,
  });

  final TrainModel train;
  final String selectedClass;
  final String boardingStation;
  final ValueChanged<String> onBoardingChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Orange top bar
          Container(
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFFFF8C42),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      train.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A2340),
                      ),
                    ),
                    _HeaderChip(label: train.type),
                    _HeaderChip(label: '#${train.number}'),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _StationSummary(
                        time: train.departureTime,
                        station: train.fromStation,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(
                        Icons.route,
                        size: 20,
                        color: Color(0xFFFF8C42),
                      ),
                    ),
                    Expanded(
                      child: _StationSummary(
                        time: train.arrivalTime,
                        station: train.toStation,
                        endAligned: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeaderChip(label: 'Duration ${train.duration}'),
                    _HeaderChip(label: 'Class $selectedClass'),
                    _HeaderChip(
                        label: train.direct ? 'Direct route' : 'With change'),
                  ],
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: boardingStation,
                  decoration: InputDecoration(
                    labelText: 'Boarding station',
                    labelStyle: const TextStyle(color: Color(0xFFFF8C42)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFFF8C42)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFFFD5B0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFFFF8C42), width: 2),
                    ),
                  ),
                  dropdownColor: Colors.white,
                  iconEnabledColor: const Color(0xFFFF8C42),
                  items: train.boardingStations
                      .map((station) => DropdownMenuItem<String>(
                            value: station,
                            child: Text(
                              station,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFF1A2340)),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) onBoardingChanged(value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StationSummary extends StatelessWidget {
  const _StationSummary({
    required this.time,
    required this.station,
    this.endAligned = false,
  });

  final String time;
  final String station;
  final bool endAligned;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          endAligned ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          time,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A2340),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          station,
          textAlign: endAligned ? TextAlign.end : TextAlign.start,
          style: const TextStyle(fontSize: 12, color: Color(0xFFFF8C42)),
        ),
      ],
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFFD5B0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFFFF8C42),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
