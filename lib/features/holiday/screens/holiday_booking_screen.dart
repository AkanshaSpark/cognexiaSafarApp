import 'package:flutter/material.dart';
import 'package:cognexiai_safar/features/holiday/utils/holiday_responsive_utils.dart';

class HolidayBookingScreen extends StatefulWidget {
  const HolidayBookingScreen({super.key});

  @override
  State<HolidayBookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<HolidayBookingScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropController = TextEditingController();

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Book a Ride'),
          centerTitle: true,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final responsive = HolidayResponsiveUtils(constraints.maxWidth);
            return Center(
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxWidth: responsive.contentMaxWidth),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(responsive.horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Where are you going?',
                        style: TextStyle(
                          fontSize: responsive.scaled(18),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: responsive.sectionSpacing),
                      TextField(
                        controller: _pickupController,
                        decoration: InputDecoration(
                          labelText: 'Pickup Location',
                          hintText: 'Enter pickup location',
                          prefixIcon: Icon(Icons.location_on,
                              size: responsive.scaled(20)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      SizedBox(height: responsive.fieldSpacing),
                      TextField(
                        controller: _dropController,
                        decoration: InputDecoration(
                          labelText: 'Drop Location',
                          hintText: 'Enter drop location',
                          prefixIcon: Icon(Icons.location_off,
                              size: responsive.scaled(20)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      SizedBox(height: responsive.scaled(24)),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Handle ride booking
                          },
                          child: Text(
                            'Search Rides',
                            style: TextStyle(fontSize: responsive.scaled(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
}
