// ============================================================
//  hotel_detail_screen.dart
//  Full hotel detail — gallery, rooms, amenities, policy
// ============================================================

import 'package:flutter/material.dart';
import '../models/hotel_model.dart';
import '../widgets/hotel_amenity_chip.dart';
import 'hotel_booking_screen.dart';

class HotelDetailScreen extends StatefulWidget {
  final HotelModel hotel;
  final HotelSearchQuery query;

  const HotelDetailScreen({super.key, required this.hotel, required this.query});

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentImageIndex = 0;
  bool _isWishlisted = false;
  RoomType? _selectedRoom;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (widget.hotel.roomTypes.isNotEmpty) {
      _selectedRoom = widget.hotel.roomTypes.first;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: hotel.images.length,
                        onPageChanged: (i) => setState(() => _currentImageIndex = i),
                        itemBuilder: (_, i) => Image.network(
                          hotel.images[i],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey.shade300,
                            child: const Center(
                              child: Icon(Icons.hotel, size: 80, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.black38,
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back, color: Colors.white),
                                onPressed: () => Navigator.maybePop(context),
                              ),
                            ),
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.black38,
                                  child: IconButton(
                                    icon: Icon(
                                      _isWishlisted ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => setState(() => _isWishlisted = !_isWishlisted),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CircleAvatar(
                                  backgroundColor: Colors.black38,
                                  child: IconButton(
                                    icon: const Icon(Icons.share_outlined, color: Colors.white),
                                    onPressed: () {},
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Image dots
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(hotel.images.length, (i) {
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: _currentImageIndex == i ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _currentImageIndex == i ? Colors.white : Colors.white54,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                      ),
                      // Image count
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_currentImageIndex + 1}/${hotel.images.length}',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hotel.name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: List.generate(
                                    hotel.starRating,
                                    (_) => const Icon(Icons.star, color: Colors.amber, size: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _RatingBox(rating: hotel.rating, reviews: hotel.reviewCount),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Color(0xFF006CE4), size: 16),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hotel.address,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          '${hotel.distanceFromCenter} km from city center · View on map',
                          style: const TextStyle(
                            color: Color(0xFF006CE4),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (hotel.policy.freeCancellation) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green.shade700, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                hotel.policy.cancellationPolicy,
                                style: TextStyle(color: Colors.green.shade800, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabDelegate(
                  TabBar(
                    controller: _tabController,
                    labelColor: const Color(0xFF006CE4),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF006CE4),
                    labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Rooms'),
                      Tab(text: 'Amenities'),
                      Tab(text: 'Policies'),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(hotel: hotel),
                _RoomsTab(
                  hotel: hotel,
                  query: widget.query,
                  selectedRoom: _selectedRoom,
                  onRoomSelected: (room) => setState(() => _selectedRoom = room),
                ),
                _AmenitiesTab(amenities: hotel.amenities),
                _PoliciesTab(policy: hotel.policy),
              ],
            ),
          ),

          // Bottom Book Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BookingBar(
              hotel: hotel,
              query: widget.query,
              selectedRoom: _selectedRoom,
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Tab: Overview ----
class _OverviewTab extends StatefulWidget {
  final HotelModel hotel;
  const _OverviewTab({required this.hotel});

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        const Text('About this property',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        AnimatedCrossFade(
          firstChild: Text(
            widget.hotel.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade700, height: 1.6),
          ),
          secondChild: Text(
            widget.hotel.description,
            style: TextStyle(color: Colors.grey.shade700, height: 1.6),
          ),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Show less' : 'Read more'),
        ),
        const Divider(),
        const SizedBox(height: 8),
        const Text('Top Amenities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.hotel.amenities
              .take(6)
              .map((a) => HotelAmenityChip(amenity: a))
              .toList(),
        ),
      ],
    );
  }
}

// ---- Tab: Rooms ----
class _RoomsTab extends StatelessWidget {
  final HotelModel hotel;
  final HotelSearchQuery query;
  final RoomType? selectedRoom;
  final Function(RoomType) onRoomSelected;

  const _RoomsTab({
    required this.hotel,
    required this.query,
    required this.selectedRoom,
    required this.onRoomSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: hotel.roomTypes.map((room) {
        final isSelected = selectedRoom?.id == room.id;
        return GestureDetector(
          onTap: () => onRoomSelected(room),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? const Color(0xFF006CE4) : Colors.grey.shade200,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Room Image
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Image.network(
                    room.images.first,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 160,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.bed, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            room.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF006CE4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Selected',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _RoomInfoChip(icon: Icons.king_bed, label: '${room.bedCount} ${room.bedType}'),
                          const SizedBox(width: 8),
                          _RoomInfoChip(icon: Icons.people, label: 'Max ${room.maxOccupancy}'),
                          const SizedBox(width: 8),
                          _RoomInfoChip(icon: Icons.square_foot, label: '${room.roomSize} m²'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: room.amenities
                            .take(5)
                            .map((a) => HotelAmenityChip(amenity: a))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${room.availableRooms} room${room.availableRooms > 1 ? 's' : ''} left',
                                style: TextStyle(
                                  color: room.availableRooms <= 3 ? Colors.red : Colors.green.shade700,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '₹${room.price.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF006CE4),
                                      ),
                                    ),
                                    const TextSpan(
                                      text: '/night',
                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          OutlinedButton(
                            onPressed: () => onRoomSelected(room),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF006CE4),
                              side: const BorderSide(color: Color(0xFF006CE4)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text(isSelected ? 'Selected ✓' : 'Select'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _RoomInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _RoomInfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}

// ---- Tab: Amenities ----
class _AmenitiesTab extends StatelessWidget {
  final List<String> amenities;
  const _AmenitiesTab({required this.amenities});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        const Text('All Amenities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        ...amenities.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: HotelAmenityTile(amenity: a),
            )),
      ],
    );
  }
}

// ---- Tab: Policies ----
class _PoliciesTab extends StatelessWidget {
  final HotelPolicy policy;
  const _PoliciesTab({required this.policy});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        _PolicyCard(
          icon: Icons.schedule,
          title: 'Check-in & Check-out',
          children: [
            _PolicyRow(label: 'Check-in', value: policy.checkIn),
            _PolicyRow(label: 'Check-out', value: policy.checkOut),
          ],
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.cancel_outlined,
          title: 'Cancellation Policy',
          children: [
            _PolicyRow(
              label: 'Free Cancellation',
              value: policy.freeCancellation ? 'Yes' : 'No',
              valueColor: policy.freeCancellation ? Colors.green : Colors.red,
            ),
            _PolicyRow(label: 'Policy', value: policy.cancellationPolicy),
          ],
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.rule,
          title: 'House Rules',
          children: [
            _PolicyRow(label: 'Pets', value: policy.petsAllowed ? 'Allowed' : 'Not Allowed'),
            _PolicyRow(label: 'Smoking', value: policy.smokingAllowed ? 'Allowed' : 'Not Allowed'),
            _PolicyRow(label: 'Age Restriction', value: policy.ageRestriction),
          ],
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.payment,
          title: 'Payment',
          children: [
            _PolicyRow(label: 'Policy', value: policy.paymentPolicy),
          ],
        ),
      ],
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _PolicyCard({required this.icon, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF006CE4), size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }
}

class _PolicyRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _PolicyRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: valueColor ?? const Color(0xFF1A1A2E),
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Bottom Booking Bar ----
class _BookingBar extends StatelessWidget {
  final HotelModel hotel;
  final HotelSearchQuery query;
  final RoomType? selectedRoom;

  const _BookingBar({required this.hotel, required this.query, required this.selectedRoom});

  @override
  Widget build(BuildContext context) {
    final room = selectedRoom ?? hotel.roomTypes.first;
    final total = room.price * query.nights * query.rooms;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).padding.bottom + 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '₹${total.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF006CE4),
                ),
              ),
              Text(
                '${query.nights} night${query.nights > 1 ? 's' : ''}, ${query.rooms} room${query.rooms > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HotelBookingScreen(
                      hotel: hotel,
                      roomType: room,
                      query: query,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006CE4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text(
                'Book Now',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Tab Delegate ----
class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}

class _RatingBox extends StatelessWidget {
  final double rating;
  final int reviews;
  const _RatingBox({required this.rating, required this.reviews});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF003580),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$reviews reviews',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
