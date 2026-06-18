import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});

  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> {
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFFFF6B35);
  static const Color accentColor = Color(0xFF00BCD4);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFF44336);
  static const Color warningColor = Color(0xFFFF9800);

  final Set<String> _expandedDomains = <String>{};

  final List<_QuickAction> _quickActions = const [
    _QuickAction(
      title: 'Share Trip',
      sheetTitle: 'Share Live Trip',
      description:
          'Share your current trip details and live location with trusted contacts so they always know where you are.',
      bullets: [
        'Share via WhatsApp, SMS or any app',
        'Includes vehicle details and route',
        'Updates automatically every 5 minutes',
      ],
      icon: Icons.share_location,
      backgroundColor: primaryColor,
    ),
    _QuickAction(
      title: 'Fake Call',
      sheetTitle: 'Fake Call',
      description:
          'If you feel unsafe or uncomfortable in any situation, trigger a fake incoming call to excuse yourself safely and without confrontation.',
      bullets: [
        'Realistic incoming call screen',
        'Set delay — 10 sec, 30 sec or 1 min',
        'Works without internet connection',
      ],
      icon: Icons.call,
      backgroundColor: successColor,
    ),
    _QuickAction(
      title: 'Check-in',
      sheetTitle: 'Safety Check-in',
      description:
          'Send a quick safety check-in to your trusted contacts to let them know you are safe and doing well.',
      bullets: [
        'One tap check-in message sent instantly',
        'Trusted contacts get your location too',
        'Schedule automatic check-ins',
      ],
      icon: Icons.check_circle,
      backgroundColor: accentColor,
    ),
    _QuickAction(
      title: "I'm Lost",
      sheetTitle: 'I Am Lost',
      description:
          'If you are lost or disoriented in an unfamiliar place, this feature helps you find your bearings and get assistance quickly.',
      bullets: [
        'Shows your current location on map',
        'Nearest landmark and address shown',
        'Share location with trusted contacts',
      ],
      icon: Icons.location_searching,
      backgroundColor: warningColor,
    ),
    _QuickAction(
      title: 'Ride Recording',
      sheetTitle: 'Ride Recording',
      description:
          'Discreetly record your cab or auto ride as safety evidence. Recording is stored securely on your device only.',
      bullets: [
        'Audio recording starts discreetly',
        'Stored locally — not uploaded anywhere',
        'Share with authorities if needed',
      ],
      icon: Icons.fiber_manual_record,
      backgroundColor: secondaryColor,
    ),
    _QuickAction(
      title: 'Medical Card',
      sheetTitle: 'Medical Info Card',
      description:
          'Your digital medical card contains critical health information that can save your life in an emergency even when you cannot speak.',
      bullets: [
        'Blood group, allergies and medications',
        'Emergency contact numbers',
        'Works offline without internet',
      ],
      icon: Icons.medical_information,
      backgroundColor: errorColor,
    ),
    _QuickAction(
      title: 'Offline Card',
      sheetTitle: 'Offline Safety Card',
      description:
          'Download your essential safety information so it is available even without internet connection in remote areas.',
      bullets: [
        'Emergency contacts saved offline',
        'Important numbers and addresses',
        'Your medical info available anytime',
      ],
      icon: Icons.download_done,
      backgroundColor: textSecondary,
    ),
    _QuickAction(
      title: 'Travel Advisory',
      sheetTitle: 'Travel Advisory',
      description:
          'Stay informed about the current safety situation at your destination including strikes, natural disasters and local alerts.',
      bullets: [
        'Real-time safety advisories',
        'Weather and disaster warnings',
        'Local events affecting travel',
      ],
      icon: Icons.travel_explore,
      backgroundColor: Color(0xFF8E24AA),
    ),
  ];

  final List<_SafetyDomain> _domains = const [
    _SafetyDomain(
      title: 'Flight Safety',
      circleBg: Color(0xFFE3F2FD),
      iconColor: Color(0xFF1E88E5),
      icon: Icons.flight_takeoff,
      features: [
        _SafetyFeature(
          name: 'Flight Delay SOS',
          icon: Icons.flight_land,
          description:
              'When your flight is delayed or cancelled, you can feel stranded and helpless. This feature gives you immediate options and assistance to handle the situation calmly.',
          bullets: [
            'Get list of next available flights instantly',
            'Find nearby hotels for overnight stays',
            'Contact airline support directly',
          ],
        ),
        _SafetyFeature(
          name: 'Lost Luggage Tracker',
          icon: Icons.luggage,
          description:
              'Losing your luggage at the airport is stressful. This feature helps you report, track and recover your lost baggage quickly with airline coordination.',
          bullets: [
            'File lost luggage report directly with airline',
            'Track real-time status of your claim',
            'Get compensation guidance if luggage is delayed',
          ],
        ),
        _SafetyFeature(
          name: 'Medical Info Card',
          icon: Icons.medical_information,
          description:
              'In a medical emergency while travelling, every second counts. Your medical info card ensures responders have critical information even if you cannot communicate.',
          bullets: [
            'Store blood group, allergies and medications',
            'Add emergency contact numbers',
            'Works completely offline — no internet needed',
          ],
        ),
        _SafetyFeature(
          name: 'Travel Insurance',
          icon: Icons.verified_user,
          description:
              'Travel insurance protects you from unexpected financial losses during your trip including flight cancellations, medical emergencies and lost belongings.',
          bullets: [
            'Coverage for flight delays and cancellations',
            'Medical emergency expenses covered',
            'Lost baggage compensation included',
          ],
        ),
        _SafetyFeature(
          name: 'Weather Safety Alert',
          icon: Icons.wb_cloudy,
          description:
              'Bad weather can disrupt your travel plans and put you at risk. Stay ahead with weather warnings for your destination before and during your journey.',
          bullets: [
            'Real-time weather alerts for destination',
            'Cyclone, flood and storm warnings',
            'Best time to travel recommendations',
          ],
        ),
      ],
    ),
    _SafetyDomain(
      title: 'Cab Safety',
      circleBg: Color.fromARGB(255, 255, 233, 201),
      iconColor: Color(0xFFC89200),
      icon: Icons.local_taxi,
      features: [
        _SafetyFeature(
          name: 'Route Deviation Alert',
          icon: Icons.alt_route,
          description:
              'If your cab driver takes an unexpected or unsafe route, this feature immediately alerts you and your trusted contacts so help can be arranged quickly.',
          bullets: [
            'Real-time route monitoring during your ride',
            'Instant alert if driver deviates from path',
            'Trusted contacts notified automatically',
          ],
        ),
        _SafetyFeature(
          name: 'Share Cab Details',
          icon: Icons.share,
          description:
              'Always let someone know which cab you are in. Share your driver details, vehicle number and live location with family or friends before starting your ride.',
          bullets: [
            'Share driver name and photo instantly',
            'Send vehicle number to trusted contacts',
            'Live location sharing throughout the ride',
          ],
        ),
        _SafetyFeature(
          name: 'Ride Recording',
          icon: Icons.videocam,
          description:
              'If you feel unsafe during a cab ride, discreetly record audio or video as evidence. The recording is stored securely on your device.',
          bullets: [
            'Discreet recording without alerting driver',
            'Stored securely on your device only',
            'Can be shared with authorities if needed',
          ],
        ),
        _SafetyFeature(
          name: 'Driver Verification',
          icon: Icons.verified,
          description:
              'Always verify your cab driver before getting in. Cross-check the driver photo, name and vehicle number with what is shown on the app.',
          bullets: [
            'Compare driver photo with booking details',
            'Verify vehicle number plate before boarding',
            'Report mismatch instantly to support',
          ],
        ),
        _SafetyFeature(
          name: 'Women Safety Mode',
          icon: Icons.woman,
          description:
              'Special safety features designed for female travellers to ensure a safer and more comfortable travel experience at all times.',
          bullets: [
            'Preference for female drivers where available',
            'Mandatory trip sharing with trusted contact',
            'One tap SOS during the ride',
          ],
        ),
      ],
    ),
    _SafetyDomain(
      title: 'Train Safety',
      circleBg: Color.fromARGB(255, 253, 234, 204),
      iconColor: Color.fromARGB(255, 251, 138, 0),
      icon: Icons.train,
      features: [
        _SafetyFeature(
          name: 'Coach Companion Alert',
          icon: Icons.people,
          description:
              'Let your loved ones know exactly where you are seated on the train. Share your coach number and seat with trusted contacts so they can track your journey.',
          bullets: [
            'Auto-share coach and berth number',
            'Trusted contacts get train details',
            'Location updates at major stations',
          ],
        ),
        _SafetyFeature(
          name: 'Station Stranded Help',
          icon: Icons.train_outlined,
          description:
              'Missing a train can be frightening especially at an unfamiliar station. This feature gives you immediate options and nearby assistance.',
          bullets: [
            'Next available train options shown instantly',
            'Nearby hotel and food options listed',
            'Emergency contact numbers for that station',
          ],
        ),
        _SafetyFeature(
          name: 'Safe Arrival Alert',
          icon: Icons.notifications_active,
          description:
              'When you reach your destination, your trusted contacts are automatically notified so they know you have arrived safely without you needing to call or message.',
          bullets: [
            'Automatic alert when train reaches destination',
            'No manual action needed from you',
            'Trusted contacts get confirmation instantly',
          ],
        ),
        _SafetyFeature(
          name: 'Emergency Chain Info',
          icon: Icons.info,
          description:
              'The emergency chain in a train should only be used in genuine emergencies. Know the correct situations and legal implications before using it.',
          bullets: [
            'When it is legal and appropriate to use',
            'Penalty for misuse — up to Rs 1000 fine',
            'How to report genuine emergencies on train',
          ],
        ),
        _SafetyFeature(
          name: 'Night Travel Tips',
          icon: Icons.nightlight,
          description:
              'Late night train journeys require extra precautions. Follow these essential safety tips to have a safe and comfortable overnight journey.',
          bullets: [
            'Lock your berth chain before sleeping',
            'Keep valuables close to your body',
            'Note emergency numbers for your train route',
          ],
        ),
      ],
    ),
    _SafetyDomain(
      title: 'Hotel Safety',
      circleBg: Color(0xFFF3E5F5),
      iconColor: Color(0xFF8E24AA),
      icon: Icons.hotel,
      features: [
        _SafetyFeature(
          name: 'Hotel Safety Checklist',
          icon: Icons.checklist,
          description:
              'When you arrive at a new hotel, a quick safety check can prevent many problems. Follow this checklist to ensure your room and surroundings are safe.',
          bullets: [
            'Check room door lock and window latches',
            'Locate emergency exits and fire escapes',
            'Verify room number matches your booking',
          ],
        ),
        _SafetyFeature(
          name: 'Daily Check-in',
          icon: Icons.today,
          description:
              'If you are travelling alone, this feature sends you a daily ping. If you do not respond, your trusted contacts are immediately alerted.',
          bullets: [
            'Daily safety ping at your preferred time',
            'Trusted contacts alerted if no response',
            'Can be paused when with known people',
          ],
        ),
        _SafetyFeature(
          name: 'Verify Hotel',
          icon: Icons.verified,
          description:
              'Fake hotels and fraudulent accommodations are a growing concern. Verify your hotel booking and legitimacy before you check in.',
          bullets: [
            'Cross-check hotel with official listings',
            'Read verified guest reviews',
            'Confirm booking directly with hotel',
          ],
        ),
        _SafetyFeature(
          name: 'Luggage Safety',
          icon: Icons.work,
          description:
              'Your luggage contains your valuables, documents and essentials. Follow these tips to keep your belongings safe during your hotel stay.',
          bullets: [
            'Use hotel locker for valuables and passport',
            'Do not leave luggage unattended in lobby',
            'Take photos of luggage before checking in',
          ],
        ),
      ],
    ),
    _SafetyDomain(
      title: 'General Safety',
      circleBg: Color(0xFFE8F5E9),
      iconColor: Color(0xFF43A047),
      icon: Icons.public,
      features: [
        _SafetyFeature(
          name: 'Solo Traveller Mode',
          icon: Icons.person_pin,
          description:
              'Travelling alone can be liberating but requires extra safety measures. Solo Traveller Mode keeps your trusted contacts informed throughout your journey automatically.',
          bullets: [
            'Share complete itinerary with trusted person',
            'Automatic location updates at key points',
            'One tap SOS available at all times',
          ],
        ),
        _SafetyFeature(
          name: 'Local Scam Alerts',
          icon: Icons.warning_amber,
          description:
              'Every city has its own common scams targeting tourists and travellers. Know what to watch out for before you arrive at your destination.',
          bullets: [
            'City-specific scam warnings',
            'Tips on how to avoid overcharging',
            'Report new scams to help other travellers',
          ],
        ),
        _SafetyFeature(
          name: 'Trusted Contacts',
          icon: Icons.contacts,
          description:
              'Add up to 3 trusted contacts who will be notified during emergencies. These contacts receive alerts when you use SOS or safety features.',
          bullets: [
            'Add family or friends as trusted contacts',
            'They receive automatic alerts in emergency',
            'Can track your live location when shared',
          ],
        ),
        _SafetyFeature(
          name: 'Blacklisted Routes',
          icon: Icons.block,
          description:
              'Some routes and areas have been flagged as unsafe by travellers and authorities. Avoid these areas especially during late night travel.',
          bullets: [
            'Updated list of unsafe routes and areas',
            'Community reported danger zones',
            'Alternative safe route suggestions',
          ],
        ),
        _SafetyFeature(
          name: 'Nearby Hospital/Police',
          icon: Icons.local_hospital,
          description:
              'In an emergency you need help fast. This feature instantly shows you the nearest hospital, police station and emergency services at your location.',
          bullets: [
            'Nearest hospital with distance and number',
            'Nearest police station details',
            'Directions to emergency services',
          ],
        ),
      ],
    ),
  ];

  final List<_Helpline> _helplines = const [
    _Helpline(
      title: 'Police',
      number: '100',
      icon: Icons.local_police,
      backgroundColor: errorColor,
    ),
    _Helpline(
      title: 'Ambulance',
      number: '108',
      icon: Icons.emergency,
      backgroundColor: warningColor,
    ),
    _Helpline(
      title: 'Railway',
      number: '139',
      icon: Icons.train,
      backgroundColor: Color.fromARGB(255, 251, 138, 0),
    ),
    _Helpline(
      title: 'Women Helpline',
      number: '1091',
      icon: Icons.woman,
      backgroundColor: Color(0xFFD81B60),
    ),
    _Helpline(
      title: 'Tourist Helpline',
      number: '1800111363',
      icon: Icons.tour,
      backgroundColor: primaryColor,
    ),
    _Helpline(
      title: 'Cyber Crime',
      number: '1930',
      icon: Icons.security,
      backgroundColor: Color(0xFF43A047),
    ),
  ];

  Future<void> _launchPhone(String number) async {
    final uri = Uri.parse('tel:$number');
    final launched = await launchUrl(uri);

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not call $number')),
      );
    }
  }

  Future<void> _showEmergencyDialog(BuildContext dialogContext) async {
    await showDialog<void>(
      context: dialogContext,
      builder: (context) {
        return AlertDialog(
          title: const Text('SOS Emergency'),
          content: const Text('Choose an emergency service to call.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _launchPhone('100');
              },
              child: const Text('Call Police (100)'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _launchPhone('108');
              },
              child: const Text('Call Ambulance (108)'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _launchPhone('1091');
              },
              child: const Text('Call Women Helpline (1091)'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showFeatureSheet({
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required List<String> bullets,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: iconColor,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    style: const TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'How it helps you',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...bullets.map(
                    (bullet) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 7),
                            decoration: BoxDecoration(
                              color: iconColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              bullet,
                              style: const TextStyle(
                                color: textPrimary,
                                fontSize: 14,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: iconColor,
                        side: BorderSide(color: iconColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _toggleDomain(String title) {
    setState(() {
      if (_expandedDomains.contains(title)) {
        _expandedDomains.remove(title);
      } else {
        _expandedDomains.add(title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: textLight,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Safety Center',
              style: TextStyle(
                color: textLight,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Your safety, our priority',
              style: TextStyle(
                color: textLight,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SosSliderButton(
              onActivated: () => _showEmergencyDialog(context),
            ),
            const SizedBox(height: 20),
            const _SectionTitle(title: 'Quick Actions'),
            const SizedBox(height: 12),
            _QuickActionsList(
              actions: _quickActions,
              onActionTap: (action) => _showFeatureSheet(
                title: action.sheetTitle,
                description: action.description,
                icon: action.icon,
                iconColor: action.backgroundColor,
                bullets: action.bullets,
              ),
            ),
            const SizedBox(height: 20),
            const _SectionTitle(title: 'Safety by Category'),
            const SizedBox(height: 12),
            ..._domains.map(
              (domain) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DomainCard(
                  domain: domain,
                  isExpanded: _expandedDomains.contains(domain.title),
                  onToggle: () => _toggleDomain(domain.title),
                  onFeatureTap: (feature, iconColor) => _showFeatureSheet(
                    title: feature.name,
                    description: feature.description,
                    icon: feature.icon,
                    iconColor: iconColor,
                    bullets: feature.bullets,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const _SectionTitle(
              title: 'Emergency Helplines',
              subtitle: 'Available 24/7',
            ),
            const SizedBox(height: 12),
            _HelplineGrid(
              helplines: _helplines,
              onHelplineTap: _launchPhone,
            ),
          ],
        ),
      ),
    );
  }
}

class SosSliderButton extends StatefulWidget {
  const SosSliderButton({super.key, required this.onActivated});

  final VoidCallback onActivated;

  @override
  State<SosSliderButton> createState() => _SosSliderButtonState();
}

class _SosSliderButtonState extends State<SosSliderButton> {
  double _dragPosition = 0.0;
  bool _isActivated = false;
  final double _thumbSize = 56.0;
  final double _trackHeight = 64.0;

  void _handleDragUpdate(DragUpdateDetails details, double sliderTrackWidth) {
    setState(() {
      _dragPosition = (details.localPosition.dx - _thumbSize / 2)
          .clamp(0.0, sliderTrackWidth - _thumbSize)
          .toDouble();
    });
  }

  void _handleDragEnd(DragEndDetails details, double sliderTrackWidth) {
    if (_dragPosition > (sliderTrackWidth - _thumbSize) * 0.85) {
      setState(() {
        _isActivated = true;
        _dragPosition = sliderTrackWidth - _thumbSize;
      });
      widget.onActivated();

      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;

        setState(() {
          _isActivated = false;
          _dragPosition = 0.0;
        });
      });
    } else {
      setState(() {
        _dragPosition = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sliderTrackWidth = constraints.maxWidth;
        final foregroundColor =
            _isActivated ? Colors.white : _SafetyScreenState.errorColor;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          height: _trackHeight,
          decoration: BoxDecoration(
            color: _isActivated ? _SafetyScreenState.errorColor : Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: _SafetyScreenState.errorColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!_isActivated)
                  Positioned(
                    left: 0,
                    child: Container(
                      width: _dragPosition + _thumbSize,
                      height: _trackHeight,
                      decoration: BoxDecoration(
                        color: _SafetyScreenState.errorColor
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(32),
                      ),
                    ),
                  ),
                if (_isActivated)
                  Center(
                    child: Text(
                      'SOS ACTIVATED',
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (!_isActivated)
                  const Center(
                    child: Text(
                      'SOS EMERGENCY',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFF44336),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                if (!_isActivated)
                  Positioned(
                    left: _dragPosition,
                    child: GestureDetector(
                      onHorizontalDragUpdate: (details) =>
                          _handleDragUpdate(details, sliderTrackWidth),
                      onHorizontalDragEnd: (details) =>
                          _handleDragEnd(details, sliderTrackWidth),
                      child: Container(
                        width: _thumbSize,
                        height: _thumbSize,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _SafetyScreenState.errorColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _SafetyScreenState.errorColor
                                  .withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.sos,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                if (!_isActivated)
                  Positioned(
                    left: _dragPosition + 60,
                    child: Row(
                      children: List.generate(
                        4,
                        (index) => Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: Color(0xFFF44336).withValues(
                            alpha: <double>[0.25, 0.40, 0.55, 0.70][index],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionsList extends StatelessWidget {
  const _QuickActionsList({
    required this.actions,
    required this.onActionTap,
  });

  final List<_QuickAction> actions;
  final void Function(_QuickAction action) onActionTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final action = actions[index];

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onActionTap(action),
            child: Ink(
              width: 68,
              height: 78,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      action.icon,
                      color: action.backgroundColor,
                      size: 20,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      action.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1F2933),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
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
}

class _DomainCard extends StatelessWidget {
  const _DomainCard({
    required this.domain,
    required this.isExpanded,
    required this.onToggle,
    required this.onFeatureTap,
  });

  final _SafetyDomain domain;
  final bool isExpanded;
  final VoidCallback onToggle;
  final void Function(_SafetyFeature feature, Color iconColor) onFeatureTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _SafetyScreenState.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onToggle,
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: domain.circleBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      domain.icon,
                      color: domain.iconColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      domain.title,
                      style: const TextStyle(
                        color: Color(0xFF1F2933),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Color(0xFF7B8794),
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  children: domain.features
                      .map(
                        (feature) => _FeatureTile(
                          feature: feature,
                          iconColor: domain.iconColor,
                          onTap: () => onFeatureTap(feature, domain.iconColor),
                        ),
                      )
                      .toList(),
                ),
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 180),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.feature,
    required this.iconColor,
    required this.onTap,
  });

  final _SafetyFeature feature;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(feature.icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                feature.name,
                style: const TextStyle(
                  color: Color(0xFF1F2933),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF7B8794),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _HelplineGrid extends StatelessWidget {
  const _HelplineGrid({
    required this.helplines,
    required this.onHelplineTap,
  });

  final List<_Helpline> helplines;
  final void Function(String number) onHelplineTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: helplines.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.9,
      ),
      itemBuilder: (context, index) {
        final helpline = helplines[index];

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onHelplineTap(helpline.number),
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _SafetyScreenState.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: helpline.backgroundColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    helpline.icon,
                    color: _SafetyScreenState.textLight,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        helpline.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF1F2933),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        helpline.number,
                        style: const TextStyle(
                          color: Color(0xFF7B8794),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1F2933),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: Color(0xFF7B8794),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.title,
    required this.sheetTitle,
    required this.description,
    required this.bullets,
    required this.icon,
    required this.backgroundColor,
  });

  final String title;
  final String sheetTitle;
  final String description;
  final List<String> bullets;
  final IconData icon;
  final Color backgroundColor;
}

class _SafetyDomain {
  const _SafetyDomain({
    required this.title,
    required this.circleBg,
    required this.iconColor,
    required this.icon,
    required this.features,
  });

  final String title;
  final Color circleBg;
  final Color iconColor;
  final IconData icon;
  final List<_SafetyFeature> features;
}

class _SafetyFeature {
  const _SafetyFeature({
    required this.name,
    required this.icon,
    required this.description,
    required this.bullets,
  });

  final String name;
  final IconData icon;
  final String description;
  final List<String> bullets;
}

class _Helpline {
  const _Helpline({
    required this.title,
    required this.number,
    required this.icon,
    required this.backgroundColor,
  });

  final String title;
  final String number;
  final IconData icon;
  final Color backgroundColor;
}
