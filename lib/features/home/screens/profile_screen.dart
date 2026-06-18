import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/auth/auth_scope.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'Guest User';
  String userEmail = 'guest@yatraone.com';
  String userMobile = '';

  static const _background = Color(0xFFF3F7FC);
  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);
  static const _razorpayBlue = Color(0xFF0B72E7);

  void _openSavedPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _SavedProfilePage()),
    );
  }

  void _openSettingsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _SettingsProfilePage()),
    );
  }

  void _openHelpSupportPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _HelpSupportProfilePage()),
    );
  }

  Future<void> _openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(currentEmail: userEmail),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      userEmail = result.toString();
    });
  }

  void _openPaymentMethodsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4E7EC),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0B72E7), Color(0xFF12B76A)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.payments_rounded,
                          color: Colors.white,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Payment Methods',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Cards, UPI, wallets and secure checkout',
                              style: TextStyle(
                                color: _muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF101828), Color(0xFF263650)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferred checkout',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Razorpay Secure',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Use cards, UPI, net banking or wallet in one protected flow.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPaymentOption(
                    icon: Icons.credit_card_rounded,
                    title: 'Credit & Debit Cards',
                    subtitle: 'Visa, Mastercard, RuPay and saved cards',
                    isSelected: true,
                  ),
                  _buildPaymentOption(
                    icon: Icons.qr_code_2_rounded,
                    title: 'UPI',
                    subtitle: 'Pay with UPI ID, QR or any UPI app',
                    trailingText: 'Fast',
                  ),
                  _buildPaymentOption(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Wallets',
                    subtitle: 'Paytm, PhonePe, Amazon Pay and more',
                  ),
                  _buildPaymentOption(
                    icon: Icons.account_balance_rounded,
                    title: 'Net Banking',
                    subtitle: 'All major Indian banks supported',
                  ),
                  _buildPaymentOption(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Travel Credits',
                    subtitle: 'Use refunds, coupons and Safar credits',
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _razorpayBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text('Preferred payment method saved'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.verified_rounded),
                      label: const Text(
                        'Save Preferred Method',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final authUser = AuthScope.of(context).currentUser;
    final displayName = authUser?.name.trim().isNotEmpty == true
        ? authUser!.name.trim()
        : userName;
    final displayEmail = authUser?.email.trim().isNotEmpty == true
        ? authUser!.email.trim()
        : userEmail;
    final displayMobile = authUser?.mobile.trim().isNotEmpty == true
        ? authUser!.mobile.trim()
        : userMobile;
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'G';

    return Scaffold(
      backgroundColor: _background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 320,
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Profile',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildProfileHeader(
                initial: initial,
                name: displayName,
                email: displayEmail,
                mobile: displayMobile,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
              child: Column(
                children: [
                  _buildTile(
                    icon: Icons.bookmark_added_rounded,
                    title: 'My Bookings',
                    subtitle: 'Flights, hotels, buses and trips',
                    iconBgColor: const Color(0xFFE3F2FD),
                    iconColor: const Color(0xFF1E88E5),
                    onTap: () => Navigator.pushNamed(context, '/my-bookings'),
                  ),
                  _buildTile(
                    icon: Icons.favorite_rounded,
                    title: 'Saved',
                    subtitle: 'Wishlist and saved travellers',
                    iconBgColor: const Color(0xFFFFF0D6),
                    iconColor: const Color(0xFFFF8A00),
                    onTap: _openSavedPage,
                  ),
                  _buildTile(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Payment Methods',
                    subtitle: 'UPI, cards, wallets and Razorpay',
                    badgeText: 'Secure',
                    iconBgColor: const Color(0xFFEAF3FF),
                    iconColor: _razorpayBlue,
                    onTap: _openPaymentMethodsSheet,
                  ),
                  _buildTile(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    subtitle: 'Notifications, language and privacy',
                    iconBgColor: const Color(0xFFFFE9C9),
                    iconColor: const Color(0xFFC89200),
                    onTap: _openSettingsPage,
                  ),
                  _buildTile(
                    icon: Icons.headset_mic_rounded,
                    title: 'Help & Support',
                    subtitle: 'Trip help, refund help and FAQs',
                    iconBgColor: const Color(0xFFE8F5E9),
                    iconColor: const Color(0xFF43A047),
                    onTap: _openHelpSupportPage,
                  ),
                  _buildTile(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    subtitle: 'Sign out from this device',
                    iconBgColor: const Color(0xFFFFE7EF),
                    iconColor: const Color(0xFFE91E63),
                    onTap: () {
                      AuthScope.of(context).logout();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader({
    required String initial,
    required String name,
    required String email,
    required String mobile,
  }) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D8EF0), Color(0xFF25B7F5)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 54, 20, 24),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.primaryColor.withValues(alpha: 0.18),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: Color(0xFF12B76A),
                      size: 19,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mobile.isEmpty ? email : '$email  |  $mobile',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _ink,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _openEditProfile,
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text(
                  'Edit Profile',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconBgColor,
    required Color iconColor,
    required VoidCallback onTap,
    String? badgeText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAF0F6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (badgeText != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF3FF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badgeText,
                                style: const TextStyle(
                                  color: _razorpayBlue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF98A2B3),
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isSelected = false,
    String? trailingText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFEAF3FF) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? _razorpayBlue : const Color(0xFFE4E7EC),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: isSelected ? _razorpayBlue : _muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (trailingText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                trailingText,
                style: const TextStyle(
                  color: Color(0xFF21883B),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            )
          else
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? _razorpayBlue : const Color(0xFF98A2B3),
            ),
        ],
      ),
    );
  }
}

class _SavedProfilePage extends StatefulWidget {
  const _SavedProfilePage();

  @override
  State<_SavedProfilePage> createState() => _SavedProfilePageState();
}

class _SavedProfilePageState extends State<_SavedProfilePage> {
  static const _background = Color(0xFFF3F7FC);
  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);

  final List<_SavedEntry> _wishlist = [
    const _SavedEntry(
      icon: Icons.flight_takeoff_rounded,
      title: 'Delhi to Mumbai',
      subtitle: 'Flexible dates saved for price alerts',
      color: Color(0xFF1E88E5),
    ),
    const _SavedEntry(
      icon: Icons.hotel_rounded,
      title: 'Goa beach hotels',
      subtitle: '4 stays saved near Calangute and Baga',
      color: Color(0xFF12B76A),
    ),
    const _SavedEntry(
      icon: Icons.luggage_rounded,
      title: 'Manali holiday package',
      subtitle: '5 days package with cab and hotel',
      color: Color(0xFFFF8A00),
    ),
  ];

  final List<_TravellerEntry> _travellers = [
    const _TravellerEntry('Guest User', 'Primary traveller'),
    const _TravellerEntry('Family Member', 'Adult traveller'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Saved'),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader('Wishlist'),
          if (_wishlist.isEmpty)
            _emptyCard(
              'No saved trips yet',
              'Tap hearts across the app to save trips here.',
            )
          else
            for (final item in _wishlist) _savedItem(item),
          const SizedBox(height: 16),
          _sectionHeader('Saved Travellers'),
          if (_travellers.isEmpty)
            _emptyCard(
              'No travellers saved',
              'Add a traveller to reuse details faster.',
            )
          else
            for (var index = 0; index < _travellers.length; index++)
              _travellerItem(index, _travellers[index]),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _addTraveller,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Add Traveller'),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 2),
      child: Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _emptyCard(String title, String subtitle) {
    return _profileCard(child: _titleSubtitle(title, subtitle));
  }

  Widget _savedItem(_SavedEntry item) {
    return _profileCard(
      child: InkWell(
        onTap: () => _message(context, '${item.title} opened'),
        child: Row(
          children: [
            _roundIcon(item.icon, item.color),
            const SizedBox(width: 13),
            Expanded(child: _titleSubtitle(item.title, item.subtitle)),
            IconButton(
              tooltip: 'Remove from saved',
              onPressed: () {
                setState(() => _wishlist.remove(item));
                _message(context, '${item.title} removed from saved');
              },
              icon: const Icon(Icons.favorite_rounded, color: Color(0xFFFF4D6D)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _travellerItem(int index, _TravellerEntry traveller) {
    return _profileCard(
      child: Row(
        children: [
          _roundIcon(Icons.person_rounded, const Color(0xFF7A5AF8)),
          const SizedBox(width: 13),
          Expanded(child: _titleSubtitle(traveller.name, traveller.type)),
          IconButton(
            tooltip: 'Edit traveller',
            onPressed: () => _editTraveller(index),
            icon: const Icon(Icons.edit_rounded, color: _muted),
          ),
        ],
      ),
    );
  }

  Future<void> _addTraveller() async {
    final name = await _travellerNameDialog('Add Traveller');
    if (name == null || name.trim().isEmpty) {
      return;
    }

    setState(() {
      _travellers.add(_TravellerEntry(name.trim(), 'Saved traveller'));
    });
    if (mounted) {
      _message(context, '${name.trim()} added to saved travellers');
    }
  }

  Future<void> _editTraveller(int index) async {
    final updatedName = await _travellerNameDialog(
      'Edit Traveller',
      initialValue: _travellers[index].name,
    );
    if (updatedName == null || updatedName.trim().isEmpty) {
      return;
    }

    setState(() {
      _travellers[index] = _TravellerEntry(
        updatedName.trim(),
        _travellers[index].type,
      );
    });
    if (mounted) {
      _message(context, 'Traveller updated');
    }
  }

  Future<String?> _travellerNameDialog(
    String title, {
    String initialValue = '',
  }) {
    final controller = TextEditingController(text: initialValue);
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Traveller name',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);
  }

  static void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
    );
  }
}

class _SavedEntry {
  const _SavedEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
}

class _TravellerEntry {
  const _TravellerEntry(this.name, this.type);

  final String name;
  final String type;
}

class _SettingsProfilePage extends StatefulWidget {
  const _SettingsProfilePage();

  @override
  State<_SettingsProfilePage> createState() => _SettingsProfilePageState();
}

class _SettingsProfilePageState extends State<_SettingsProfilePage> {
  bool tripAlerts = true;
  bool priceAlerts = true;
  bool biometric = false;
  bool marketing = false;
  String language = 'English';

  static const _background = Color(0xFFF3F7FC);
  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _settingsTile(
            icon: Icons.notifications_active_rounded,
            title: 'Trip notifications',
            subtitle: 'Booking, gate, hotel and cab alerts',
            value: tripAlerts,
            onChanged: (value) => setState(() => tripAlerts = value),
          ),
          _settingsTile(
            icon: Icons.trending_down_rounded,
            title: 'Price alerts',
            subtitle: 'Notify when saved trips get cheaper',
            value: priceAlerts,
            onChanged: (value) => setState(() => priceAlerts = value),
          ),
          _settingsTile(
            icon: Icons.fingerprint_rounded,
            title: 'Biometric unlock',
            subtitle: 'Use device security before payments',
            value: biometric,
            onChanged: (value) => setState(() => biometric = value),
          ),
          _settingsTile(
            icon: Icons.local_offer_rounded,
            title: 'Deals and offers',
            subtitle: 'Personalised travel offers',
            value: marketing,
            onChanged: (value) => setState(() => marketing = value),
          ),
          const SizedBox(height: 10),
          _actionTile(
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: language,
            onTap: _openLanguagePage,
          ),
          _actionTile(
            icon: Icons.lock_rounded,
            title: 'Privacy & data',
            subtitle: 'Manage account security and data sharing',
            onTap: _openPrivacyPage,
          ),
        ],
      ),
    );
  }

  Future<void> _openLanguagePage() async {
    final selectedLanguage = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => _LanguageSettingsPage(currentLanguage: language),
      ),
    );

    if (!mounted || selectedLanguage == null) {
      return;
    }

    setState(() => language = selectedLanguage);
    _message('Language saved as $selectedLanguage');
  }

  Future<void> _openPrivacyPage() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const _PrivacyDataSettingsPage()),
    );

    if (!mounted || saved != true) {
      return;
    }

    _message('Privacy preferences saved');
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _profileCard(
      child: Row(
        children: [
          _roundIcon(icon, const Color(0xFF1E88E5)),
          const SizedBox(width: 13),
          Expanded(child: _titleSubtitle(title, subtitle)),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _profileCard(
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            _roundIcon(icon, const Color(0xFFC89200)),
            const SizedBox(width: 13),
            Expanded(child: _titleSubtitle(title, subtitle)),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
    );
  }
}

class _LanguageSettingsPage extends StatefulWidget {
  const _LanguageSettingsPage({required this.currentLanguage});

  final String currentLanguage;

  @override
  State<_LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<_LanguageSettingsPage> {
  late String selectedLanguage = widget.currentLanguage;

  static const _background = Color(0xFFF3F7FC);
  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);
  static const _languages = [
    'English',
    'Hindi',
    'Marathi',
    'Tamil',
    'Telugu',
    'Kannada',
    'Bengali',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Language'),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final language in _languages)
            _profileCard(
              child: RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFF1E88E5),
                value: language,
                groupValue: selectedLanguage,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() => selectedLanguage = value);
                },
                title: Text(
                  language,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  language == 'English'
                      ? 'Default app language'
                      : 'Use $language across the app',
                  style: const TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => Navigator.pop(context, selectedLanguage),
              icon: const Icon(Icons.check_rounded),
              label: const Text(
                'Save Language',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyDataSettingsPage extends StatefulWidget {
  const _PrivacyDataSettingsPage();

  @override
  State<_PrivacyDataSettingsPage> createState() =>
      _PrivacyDataSettingsPageState();
}

class _PrivacyDataSettingsPageState extends State<_PrivacyDataSettingsPage> {
  static const _secureCheckoutKey = 'privacy_secure_checkout';
  static const _dataSharingKey = 'privacy_partner_data_sharing';
  static const _locationKey = 'privacy_location_personalisation';
  static const _receiptsKey = 'privacy_receipt_history';

  bool secureCheckout = true;
  bool dataSharing = false;
  bool locationPersonalisation = true;
  bool downloadReceipts = true;
  bool _loading = true;

  static const _background = Color(0xFFF3F7FC);
  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);

  @override
  void initState() {
    super.initState();
    _loadPrivacySettings();
  }

  Future<void> _loadPrivacySettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }

    setState(() {
      secureCheckout = prefs.getBool(_secureCheckoutKey) ?? secureCheckout;
      dataSharing = prefs.getBool(_dataSharingKey) ?? dataSharing;
      locationPersonalisation =
          prefs.getBool(_locationKey) ?? locationPersonalisation;
      downloadReceipts = prefs.getBool(_receiptsKey) ?? downloadReceipts;
      _loading = false;
    });
  }

  Future<void> _savePrivacySettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_secureCheckoutKey, secureCheckout);
    await prefs.setBool(_dataSharingKey, dataSharing);
    await prefs.setBool(_locationKey, locationPersonalisation);
    await prefs.setBool(_receiptsKey, downloadReceipts);
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Privacy & data'),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const LinearProgressIndicator(minHeight: 3)
          else
            const SizedBox.shrink(),
          if (_loading) const SizedBox(height: 12),
          _privacySwitch(
            icon: Icons.lock_rounded,
            title: 'Secure checkout',
            subtitle: 'Ask for extra verification before payments',
            value: secureCheckout,
            onChanged: (value) => setState(() => secureCheckout = value),
          ),
          _privacySwitch(
            icon: Icons.share_rounded,
            title: 'Partner data sharing',
            subtitle: 'Share limited trip data with hotels, airlines and cabs',
            value: dataSharing,
            onChanged: (value) => setState(() => dataSharing = value),
          ),
          _privacySwitch(
            icon: Icons.location_on_rounded,
            title: 'Location personalisation',
            subtitle: 'Use location to improve nearby travel suggestions',
            value: locationPersonalisation,
            onChanged: (value) =>
                setState(() => locationPersonalisation = value),
          ),
          _privacySwitch(
            icon: Icons.receipt_long_rounded,
            title: 'Receipt history',
            subtitle: 'Keep invoices and tickets available in My Bookings',
            value: downloadReceipts,
            onChanged: (value) => setState(() => downloadReceipts = value),
          ),
          const SizedBox(height: 8),
          _profileCard(
            child: InkWell(
              onTap: _requestDataExport,
              child: Row(
                children: [
                  _roundIcon(
                    Icons.download_rounded,
                    const Color(0xFF12B76A),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: _titleSubtitle(
                      'Export account data',
                      'Request a copy of trips, profile and receipts',
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _muted),
                ],
              ),
            ),
          ),
          _profileCard(
            child: InkWell(
              onTap: _openDeleteAccountRequest,
              child: Row(
                children: [
                  _roundIcon(
                    Icons.delete_outline_rounded,
                    const Color(0xFFE91E63),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: _titleSubtitle(
                      'Delete account',
                      'Start account closure and data deletion request',
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _loading ? null : _savePrivacySettings,
              icon: const Icon(Icons.verified_user_rounded),
              label: const Text(
                'Save Privacy Settings',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _privacySwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _profileCard(
      child: Row(
        children: [
          _roundIcon(icon, const Color(0xFFC89200)),
          const SizedBox(width: 13),
          Expanded(child: _titleSubtitle(title, subtitle)),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Future<void> _requestDataExport() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export account data?'),
          content: const Text(
            'We will prepare trips, profile details, receipts and invoices for download.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.download_rounded),
              label: const Text('Request export'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Account data export requested'),
        ),
      );
    }
  }

  Future<void> _openDeleteAccountRequest() async {
    final reasonController = TextEditingController();
    final requested = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete account request'),
          content: TextField(
            controller: reasonController,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Submit request'),
            ),
          ],
        );
      },
    ).whenComplete(reasonController.dispose);

    if (requested == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Delete account request submitted'),
        ),
      );
    }
  }
}

class _HelpSupportProfilePage extends StatelessWidget {
  const _HelpSupportProfilePage();

  static const _background = Color(0xFFF3F7FC);
  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF12B76A), Color(0xFF1D8EF0)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.support_agent_rounded, color: Colors.white, size: 34),
                SizedBox(height: 12),
                Text(
                  'How can we help?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Get trip assistance, refund help and booking answers.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _supportTile(
            context,
            icon: Icons.confirmation_number_rounded,
            title: 'Booking Help',
            subtitle: 'Change trip, resend ticket or check status',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _BookingHelpPage()),
            ),
          ),
          _supportTile(
            context,
            icon: Icons.currency_rupee_rounded,
            title: 'Refunds',
            subtitle: 'Track refund timelines and cancellation policy',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _RefundsSupportPage()),
            ),
          ),
          _supportTile(
            context,
            icon: Icons.chat_bubble_rounded,
            title: 'Chat with Support',
            subtitle: 'Connect with the support desk',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _ChatSupportPage()),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'FAQs',
            style: TextStyle(
              color: _ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          _faq('How do I cancel a booking?',
              'Open My Bookings, choose the trip and use Cancel Booking where policy allows.'),
          _faq('When will refunds arrive?',
              'Most refunds are processed to the original payment method after partner confirmation.'),
          _faq('Can I update traveller details?',
              'Traveller details can be updated before final ticketing on supported bookings.'),
        ],
      ),
    );
  }

  Widget _supportTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _profileCard(
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            _roundIcon(icon, const Color(0xFF43A047)),
            const SizedBox(width: 13),
            Expanded(child: _titleSubtitle(title, subtitle)),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    );
  }

  Widget _faq(String question, String answer) {
    return _profileCard(
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: Text(
          question,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                answer,
                style: const TextStyle(
                  color: _muted,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingHelpPage extends StatelessWidget {
  const _BookingHelpPage();

  static const _ink = Color(0xFF101828);

  @override
  Widget build(BuildContext context) {
    return _SupportDetailScaffold(
      title: 'Booking Help',
      icon: Icons.confirmation_number_rounded,
      accent: const Color(0xFF12B76A),
      children: [
        _profileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Find a booking',
                style: TextStyle(
                  color: _ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Booking ID or PNR',
                  prefixIcon: Icon(Icons.search_rounded),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _showSupportSnack(
                    context,
                    'We are checking this booking.',
                  ),
                  icon: const Icon(Icons.manage_search_rounded),
                  label: const Text('Check status'),
                ),
              ),
            ],
          ),
        ),
        _SupportOption(
          icon: Icons.edit_calendar_rounded,
          title: 'Change trip',
          subtitle: 'Request date, route or traveller changes where allowed.',
          onTap: () => _showSupportSnack(context, 'Change request submitted.'),
        ),
        _SupportOption(
          icon: Icons.mark_email_read_rounded,
          title: 'Resend ticket',
          subtitle: 'Send your latest ticket to the registered email/mobile.',
          onTap: () => _showSupportSnack(context, 'Ticket resend requested.'),
        ),
        _SupportOption(
          icon: Icons.receipt_long_rounded,
          title: 'Download invoice',
          subtitle: 'Generate a GST invoice or payment receipt.',
          onTap: () => _showSupportSnack(context, 'Invoice request queued.'),
        ),
      ],
    );
  }
}

class _RefundsSupportPage extends StatelessWidget {
  const _RefundsSupportPage();

  static const _ink = Color(0xFF101828);
  static const _muted = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    return _SupportDetailScaffold(
      title: 'Refunds',
      icon: Icons.currency_rupee_rounded,
      accent: const Color(0xFF0B72E7),
      children: [
        _profileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Refund tracker',
                style: TextStyle(
                  color: _ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 14),
              _RefundStep(
                'Cancellation confirmed',
                'Partner has accepted the cancellation.',
                true,
              ),
              _RefundStep(
                'Refund initiated',
                'Amount is being sent to the payment method.',
                true,
              ),
              _RefundStep(
                'Bank processing',
                'Usually completes within 3-7 working days.',
                false,
              ),
            ],
          ),
        ),
        _SupportOption(
          icon: Icons.policy_rounded,
          title: 'Cancellation policy',
          subtitle: 'Review fare rules, deductions and partner charges.',
          onTap: () => _showCancellationPolicy(context),
        ),
        _SupportOption(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Track a refund',
          subtitle: 'Use booking ID, PNR or payment reference.',
          onTap: () => _showRefundTracker(context),
        ),
        _profileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Need a refund review?',
                style: TextStyle(color: _ink, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                'Share your booking reference and our team will verify the latest partner status.',
                style: TextStyle(color: _muted, height: 1.4),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _requestRefundReview(context),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: const Text('Request review'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Future<void> _showCancellationPolicy(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancellation policy'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '- Refund depends on supplier fare rules and cancellation time.',
              ),
              SizedBox(height: 8),
              Text(
                '- Partner charges, convenience fee and used discounts may be deducted.',
              ),
              SizedBox(height: 8),
              Text(
                '- Bank processing usually takes 3-7 working days after initiation.',
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  static Future<void> _showRefundTracker(BuildContext context) async {
    final controller = TextEditingController();
    final reference = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Track a refund'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Booking ID, PNR or payment reference',
              prefixIcon: Icon(Icons.search_rounded),
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Track'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);

    final cleanReference = reference?.trim();
    if (cleanReference == null || cleanReference.isEmpty || !context.mounted) {
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Refund $cleanReference'),
          content: const Text(
            'Status: Refund initiated. Your bank is processing the amount now. Expected completion is 3-7 working days.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const _ChatSupportPage()),
                );
              },
              child: const Text('Chat now'),
            ),
          ],
        );
      },
    );
  }

  static Future<void> _requestRefundReview(BuildContext context) async {
    final controller = TextEditingController();
    final reference = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Request refund review'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Booking reference',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);

    if (reference == null || reference.trim().isEmpty || !context.mounted) {
      return;
    }

    _showSupportSnack(
      context,
      'Refund review requested for ${reference.trim().toUpperCase()}',
    );
  }
}

class _ChatSupportPage extends StatefulWidget {
  const _ChatSupportPage();

  @override
  State<_ChatSupportPage> createState() => _ChatSupportPageState();
}

class _ChatSupportPageState extends State<_ChatSupportPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text: 'Hi, welcome to Cognexiai Safar support.',
      fromUser: false,
    ),
    const _ChatMessage(
      text:
          'Ask me about refunds, booking changes, tickets, payments, hotels, flights, trains, cabs, privacy or saved travellers. I reply instantly.',
      fromUser: false,
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? preset]) {
    if (preset != null) {
      _messageController.text = preset;
    }
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }

    final reply = _SupportAssistant.reply(text);
    setState(() {
      _messages.add(_ChatMessage(text: text, fromUser: true));
      _messages.add(_ChatMessage(text: reply, fromUser: false));
      _messageController.clear();
    });
    _scrollToLatest();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        title: const Text('Chat with Support'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF101828),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.fromUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 520),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: message.fromUser
                          ? const Color(0xFF0B72E7)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEAF0F6)),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: message.fromUser
                            ? Colors.white
                            : const Color(0xFF101828),
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _quickReply('Track refund'),
                  _quickReply('Cancel booking'),
                  _quickReply('Resend ticket'),
                  _quickReply('Payment failed'),
                  _quickReply('Talk to human'),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Type your message',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'Send',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickReply(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(text),
        avatar: const Icon(Icons.bolt_rounded, size: 18),
        onPressed: () => _sendMessage(text),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.fromUser});

  final String text;
  final bool fromUser;
}

class _SupportAssistant {
  static String reply(String input) {
    final text = input.toLowerCase();
    final reference = _extractReference(input);

    if (_containsAny(
      text,
      ['human', 'agent', 'executive', 'call back', 'callback'],
    )) {
      return 'I can connect you to a support executive. Share your booking ID and mobile number, and I will prepare the case summary for faster handoff.';
    }

    if (_containsAny(text, ['refund', 'money back', 'deduct', 'chargeback'])) {
      final prefix = reference == null ? '' : 'For $reference: ';
      return '${prefix}refunds move through partner confirmation, refund initiation, then bank processing. If it is already initiated, banks usually finish in 3-7 working days. Send the booking ID or payment reference and I can help track the exact stage.';
    }

    if (_containsAny(text, ['cancel', 'cancellation'])) {
      return 'To cancel, open My Bookings, choose the trip, then tap Cancel Booking if the fare rules allow it. The app shows any deduction before final confirmation, so you can review the refund before submitting.';
    }

    if (_containsAny(
      text,
      ['ticket', 'invoice', 'receipt', 'voucher', 'download', 'resend'],
    )) {
      return 'Open My Bookings and select the trip to download or resend the ticket, voucher, receipt or GST invoice. If it is missing, send the booking ID and I will queue a resend check.';
    }

    if (_containsAny(
      text,
      ['payment', 'paid', 'failed', 'upi', 'card', 'wallet', 'razorpay'],
    )) {
      return 'For payment issues: do not retry more than once if money was deducted. Check My Bookings first. If no booking appears after 15 minutes, share the payment reference or UPI transaction ID so support can trace it.';
    }

    if (_containsAny(text, ['flight', 'airline', 'pnr', 'baggage', 'seat'])) {
      return 'For flights, use the airline PNR in My Bookings to check ticket status, baggage, seat and meal details. Date or passenger changes depend on airline fare rules.';
    }

    if (_containsAny(text, ['train', 'irctc', 'coach', 'platform'])) {
      return 'For trains, use the PNR screen to check live ticket status. Coach position, food on train, and schedule tools are available inside the Train section.';
    }

    if (_containsAny(text, ['hotel', 'check in', 'check-in', 'room'])) {
      return 'For hotels, open the booking voucher for address, check-in time and guest details. Free cancellation and date changes depend on the hotel policy shown on the booking.';
    }

    if (_containsAny(text, ['cab', 'driver', 'ride', 'pickup', 'drop'])) {
      return 'For cab trips, check My Bookings for driver assignment, pickup details and invoice. If pickup is urgent, share the booking ID and city so support can prioritize it.';
    }

    if (_containsAny(
      text,
      ['saved', 'traveller', 'wishlist', 'favorite', 'favourite'],
    )) {
      return 'Saved trips and travellers are under Profile > Saved. You can remove saved trips with the heart icon, edit traveller names, and add a new traveller for faster checkout.';
    }

    if (_containsAny(
      text,
      ['privacy', 'data', 'delete account', 'secure checkout', 'location'],
    )) {
      return 'Privacy controls are under Profile > Settings > Privacy & data. You can save secure checkout, partner sharing, location personalisation and receipt history preferences there.';
    }

    if (_containsAny(text, ['offer', 'coupon', 'promo', 'discount'])) {
      return 'Apply coupons on the review or payment page before checkout. If a code fails, check minimum fare, route, travel date and payment-method conditions.';
    }

    if (reference != null) {
      return 'I found reference $reference. Tell me the issue type, such as refund, ticket, cancellation, payment, hotel, flight, train or cab, and I will give the fastest next step.';
    }

    return 'I can help right away. Please type your issue with a booking ID or PNR if you have one. Examples: "track refund ABC123", "payment failed", "resend ticket", or "cancel booking".';
  }

  static bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }

  static String? _extractReference(String input) {
    final match = RegExp(r'\b[A-Z0-9]{5,12}\b').firstMatch(input.toUpperCase());
    return match?.group(0);
  }
}

class _SupportDetailScaffold extends StatelessWidget {
  const _SupportDetailScaffold({
    required this.title,
    required this.icon,
    required this.accent,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF101828),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _SupportOption extends StatelessWidget {
  const _SupportOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _profileCard(
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            _roundIcon(icon, const Color(0xFF43A047)),
            const SizedBox(width: 13),
            Expanded(child: _titleSubtitle(title, subtitle)),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF667085)),
          ],
        ),
      ),
    );
  }
}

class _RefundStep extends StatelessWidget {
  const _RefundStep(this.title, this.subtitle, this.done);

  final String title;
  final String subtitle;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: done ? const Color(0xFF12B76A) : const Color(0xFF98A2B3),
          ),
          const SizedBox(width: 12),
          Expanded(child: _titleSubtitle(title, subtitle)),
        ],
      ),
    );
  }
}

void _showSupportSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(message),
    ),
  );
}

Widget _profileCard({required Widget child}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEAF0F6)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 14,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: child,
  );
}

Widget _roundIcon(IconData icon, Color color) {
  return Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color),
  );
}

Widget _titleSubtitle(String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFF101828),
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFF667085),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}
