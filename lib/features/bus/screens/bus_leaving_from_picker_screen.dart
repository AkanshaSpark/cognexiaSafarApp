import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BusLeavingFromPickerScreen extends StatefulWidget {
  const BusLeavingFromPickerScreen({super.key});

  @override
  State<BusLeavingFromPickerScreen> createState() =>
      _BusLeavingFromPickerScreenState();
}

class _BusLeavingFromPickerScreenState extends State<BusLeavingFromPickerScreen> {
  static const Color _pageBg = Color(0xFFF5F6F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _divider = Color(0xFFE6E6E6);

  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, String>> _popularCities = const [
    {'city': 'Mumbai', 'state': 'Maharashtra'},
    {'city': 'Pune', 'state': 'Maharashtra'},
    {'city': 'Nashik', 'state': 'Maharashtra'},
    {'city': 'Nagpur', 'state': 'Maharashtra'},
    {'city': 'Bengaluru', 'state': 'Karnataka'},
    {'city': 'Hyderabad', 'state': 'Telangana'},
    {'city': 'Chennai', 'state': 'Tamil Nadu'},
    {'city': 'Ahmedabad', 'state': 'Gujarat'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredCities = _popularCities.where((entry) {
      if (query.isEmpty) return true;
      final city = entry['city']!.toLowerCase();
      final state = entry['state']!.toLowerCase();
      return city.contains(query) || state.contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: const Text(
          'Leaving From',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                decoration: InputDecoration(
                  hintText: 'Start Typing...',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade600,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.my_location_outlined),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.primaryColor),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Popular Cities',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.separated(
                  itemCount: filteredCities.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: _divider),
                  itemBuilder: (context, index) {
                    final city = filteredCities[index];
                    return ListTile(
                      onTap: () => Navigator.pop(context, city['city']),
                      title: Text(
                        city['city']!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      subtitle: Text(
                        city['state']!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
