// ============================================================
//  hotel_detail_screen.dart
//  Full hotel detail — gallery, rooms, amenities, policy
// ============================================================

import 'package:cognexiai_safar/features/hotel/models/hotel_model.dart';
import 'package:cognexiai_safar/features/hotel/screens/hotel_booking_screen.dart';
import 'package:cognexiai_safar/features/hotel/theme/hotel_app_theme.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_amenity_chip.dart';
import 'package:cognexiai_safar/features/hotel/widgets/hotel_circle_icon.dart';
import 'package:flutter/material.dart';

// Interior gallery — exact set provided by user (no promotional/offer images)
const List<String> _hotelInteriorAssets = [
  'assets/hotel/images/5b3ab9f6442011ea8f630242ac110004.jpg',
  'assets/hotel/images/201202131811458910-0e3872361f3c11eb9c300242ac110003.webp',
  'assets/hotel/images/ace227e2_z.webp',
  'assets/hotel/images/caa4bd9e_z.webp',
  'assets/hotel/images/image.png',
  'assets/hotel/images/img0.webp',
  'assets/hotel/images/img00.webp',
  'assets/hotel/images/img2.webp',
  'assets/hotel/images/img3.webp',
  'assets/hotel/images/img11.webp',
];

class HotelDetailScreen extends StatefulWidget {
  final HotelModel hotel;
  final HotelSearchQuery query;

  const HotelDetailScreen({
    super.key,
    required this.hotel,
    required this.query,
  });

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
    _tabController = TabController(length: 6, vsync: this);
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
      backgroundColor: AppColors.background,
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
                        onPageChanged: (i) =>
                            setState(() => _currentImageIndex = i),
                        itemBuilder: (_, i) => _HotelAdaptiveImage(
                          image: hotel.images[i],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          fallback: Container(
                            color: AppColors.background,
                            child: const Center(
                              child: HotelCircleIcon(
                                icon: Icons.hotel,
                                size: 72,
                                iconSize: 36,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.fromLTRB(
                            MediaQuery.sizeOf(context).width >= 600 ? 24 : 16,
                            MediaQuery.paddingOf(context).top + 8,
                            MediaQuery.sizeOf(context).width >= 600 ? 24 : 16,
                            10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.border.withValues(alpha: 0.35),
                                width: 1,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _HeaderIconButton(
                                icon: Icons.arrow_back,
                                onPressed: () => Navigator.maybePop(context),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _HeaderIconButton(
                                    icon: _isWishlisted
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    iconColor: _isWishlisted
                                        ? AppColors.error
                                        : AppColors.textPrimary,
                                    onPressed: () {
                                      setState(() {
                                        _isWishlisted = !_isWishlisted;
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _HeaderIconButton(
                                    icon: Icons.share_outlined,
                                    onPressed: () {
                                      // SHARE FUNCTION
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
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
                              margin: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              width: _currentImageIndex == i ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _currentImageIndex == i
                                    ? AppColors.textLight
                                    : AppColors.textLight.withValues(
                                        alpha: 0.54,
                                      ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                      ),
                      // Image count
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.textPrimary.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_currentImageIndex + 1}/${hotel.images.length}',
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 12,
                            ),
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
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: List.generate(
                                    hotel.starRating,
                                    (_) => const Padding(
                                      padding: EdgeInsets.only(right: 3),
                                      child: HotelCircleIcon(
                                        icon: Icons.star,
                                        size: 24,
                                        iconSize: 12,
                                        padding: EdgeInsets.all(5),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _RatingBox(
                            rating: hotel.rating,
                            reviews: hotel.reviewCount,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const HotelCircleIcon(
                            icon: Icons.location_on,
                            size: 28,
                            iconSize: 14,
                            padding: EdgeInsets.all(6),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hotel.address,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () => _tabController.animateTo(3),
                        child: Text(
                          '${hotel.distanceFromCenter} km from city center · View on map',
                          style: TextStyle(
                            color: AppColors.iconColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (hotel.policy.freeCancellation) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const HotelCircleIcon(
                                icon: Icons.check_circle,
                                size: 28,
                                iconSize: 14,
                                padding: EdgeInsets.all(6),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  hotel.policy.cancellationPolicy,
                                  softWrap: true,
                                  style: TextStyle(
                                    color: AppColors.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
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
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelColor: AppColors.iconColor,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    indicatorSize: TabBarIndicatorSize.label,
                    indicator: UnderlineTabIndicator(
                      borderSide: BorderSide(
                        color: AppColors.iconColor,
                        width: 3,
                      ),
                      insets: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    splashBorderRadius: BorderRadius.circular(12),
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      letterSpacing: 0.1,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Rooms'),
                      Tab(text: 'Amenities'),
                      Tab(text: 'Images'),
                      Tab(text: 'Maps'),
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
                  onRoomSelected: (room) =>
                      setState(() => _selectedRoom = room),
                ),
                _AmenitiesTab(amenities: hotel.amenities),
                _ImagesTab(
                  images: hotel.images,
                  imageCategories: hotel.imageCategories,
                ),
                _MapsTab(hotel: hotel),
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
        const Text(
          'About this property',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        AnimatedCrossFade(
          firstChild: Text(
            widget.hotel.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textSecondary, height: 1.6),
          ),
          secondChild: Text(
            widget.hotel.description,
            style: TextStyle(color: AppColors.textSecondary, height: 1.6),
          ),
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(_expanded ? 'Show less' : 'Read more'),
        ),
        const Divider(),
        const SizedBox(height: 8),
        const Text(
          'Top Amenities',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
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
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.iconColor : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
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
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  child: _HotelAdaptiveImage(
                    image: room.images.first,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    fallback: Container(
                      height: 160,
                      color: AppColors.background,
                      child: const Center(
                        child: HotelCircleIcon(
                          icon: Icons.bed,
                          size: 56,
                          iconSize: 28,
                        ),
                      ),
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
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.iconColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Selected',
                                style: TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _RoomInfoChip(
                            icon: Icons.king_bed,
                            label: '${room.bedCount} ${room.bedType}',
                          ),
                          const SizedBox(width: 8),
                          _RoomInfoChip(
                            icon: Icons.people,
                            label: 'Max ${room.maxOccupancy}',
                          ),
                          const SizedBox(width: 8),
                          _RoomInfoChip(
                            icon: Icons.square_foot,
                            label: '${room.roomSize} m²',
                          ),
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
                                  color: room.availableRooms <= 3
                                      ? AppColors.error
                                      : AppColors.success,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '₹${room.price.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.iconColor,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: '/night',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          OutlinedButton(
                            onPressed: () => onRoomSelected(room),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.iconColor,
                              side: const BorderSide(
                                color: AppColors.iconColor,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              isSelected ? 'Selected ✓' : 'Select',
                            ),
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
        HotelCircleIcon(
          icon: icon,
          size: 24,
          iconSize: 12,
          padding: const EdgeInsets.all(5),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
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
        const Text(
          'All Amenities',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ...amenities.map(
          (a) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HotelAmenityTile(amenity: a),
          ),
        ),
      ],
    );
  }
}

// ---- Tab: Images ----
class _ImagesTab extends StatefulWidget {
  final List<String> images;
  final Map<String, List<String>> imageCategories;

  const _ImagesTab({
    required this.images,
    required this.imageCategories,
  });

  @override
  State<_ImagesTab> createState() => _ImagesTabState();
}

class _ImagesTabState extends State<_ImagesTab> {
  final int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final activeImage = images.isNotEmpty
        ? images[_currentImageIndex.clamp(0, images.length - 1)]
        : null;

    return Column(
      children: [
        Expanded(
          child: Column(
            children: [
              if (activeImage != null)
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                    child: _HotelAdaptiveImage(
                      image: activeImage,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      fallback: Container(
                        color: AppColors.background,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: const Center(
                      child: Icon(
                        Icons.photo_library,
                        size: 48,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              Container(
                width: double.infinity,
              color: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Photos',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${_currentImageIndex + 1}/${images.length}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Interior Gallery',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: _hotelInteriorAssets.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    final asset = _hotelInteriorAssets[index];
                    return GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _FullScreenGalleryPage(
                            images: _hotelInteriorAssets,
                            initialIndex: index,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          asset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.background,
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FullScreenGalleryPage extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _FullScreenGalleryPage({
    required this.images,
    this.initialIndex = 0,
  });

  @override
  State<_FullScreenGalleryPage> createState() => _FullScreenGalleryPageState();
}

class _FullScreenGalleryPageState extends State<_FullScreenGalleryPage> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('${_currentIndex + 1}/${widget.images.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (context, index) {
          final asset = widget.images[index];
          return Center(
            child: InteractiveViewer(
              child: Image.asset(
                asset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.black,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.white54,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---- Tab: Maps ----
class _MapsTab extends StatelessWidget {
  final HotelModel hotel;
  const _MapsTab({required this.hotel});

  @override
  Widget build(BuildContext context) {
    final latitude = hotel.geoLocation.latitude;
    final longitude = hotel.geoLocation.longitude;
    final staticMapUrl = Uri.https(
      'staticmap.openstreetmap.de',
      '/staticmap.php',
      <String, String>{
        'center': '$latitude,$longitude',
        'zoom': '15',
        'size': '900x420',
        'markers': '$latitude,$longitude,red-pushpin',
      },
    ).toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        const Text(
          'Hotel Location',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            staticMapUrl,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 220,
              color: AppColors.background,
              alignment: Alignment.center,
              child: const HotelCircleIcon(
                icon: Icons.map_outlined,
                size: 56,
                iconSize: 28,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
           color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const HotelCircleIcon(
                    icon: Icons.location_on,
                    size: 28,
                    iconSize: 14,
                    padding: EdgeInsets.all(6),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      hotel.address,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Coordinates: ${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                '${hotel.distanceFromCenter.toStringAsFixed(1)} km from city center',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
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
              valueColor:
                  policy.freeCancellation ? AppColors.success : AppColors.error,
            ),
            _PolicyRow(label: 'Policy', value: policy.cancellationPolicy),
          ],
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.rule,
          title: 'House Rules',
          children: [
            _PolicyRow(
              label: 'Pets',
              value: policy.petsAllowed ? 'Allowed' : 'Not Allowed',
            ),
            _PolicyRow(
              label: 'Smoking',
              value: policy.smokingAllowed ? 'Allowed' : 'Not Allowed',
            ),
            _PolicyRow(label: 'Age Restriction', value: policy.ageRestriction),
          ],
        ),
        const SizedBox(height: 12),
        _PolicyCard(
          icon: Icons.payment,
          title: 'Payment',
          children: [_PolicyRow(label: 'Policy', value: policy.paymentPolicy)],
        ),
      ],
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _PolicyCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
       color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HotelCircleIcon(icon: icon, size: 32, iconSize: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  softWrap: true,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 340;

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  softWrap: true,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  label,
                  softWrap: true,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: Text(
                  value,
                  softWrap: true,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---- Bottom Booking Bar ----
class _BookingBar extends StatelessWidget {
  final HotelModel hotel;
  final HotelSearchQuery query;
  final RoomType? selectedRoom;

  const _BookingBar({
    required this.hotel,
    required this.query,
    required this.selectedRoom,
  });

  @override
  Widget build(BuildContext context) {
    final room = selectedRoom ?? hotel.roomTypes.first;
    final durationCount = query.hours > 0 ? query.hours : query.nights;
    final total = room.price * durationCount * query.rooms;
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
            color: AppColors.shadow,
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
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.iconColor,
                ),
              ),
              Text(
                query.hours > 0
                    ? '${query.hours} hour${query.hours > 1 ? 's' : ''}, ${query.rooms} room${query.rooms > 1 ? 's' : ''}'
                    : '${query.nights} night${query.nights > 1 ? 's' : ''}, ${query.rooms} room${query.rooms > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  _hotelFlowRoute(
                    HotelBookingScreen(
                      hotel: hotel,
                      roomType: room,
                      query: query,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.iconColor,
                foregroundColor: AppColors.textLight,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onPressed;

  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
    this.iconColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: SizedBox.square(
          dimension: 40,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: AppColors.card, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

class _HotelAdaptiveImage extends StatelessWidget {
  final String image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget fallback;

  const _HotelAdaptiveImage({
    required this.image,
    this.width,
    this.height,
    required this.fit,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return Image.asset(
      image,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

Route<T> _hotelFlowRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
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
            color: Colors.yellow,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.textLight,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('$reviews reviews',
            style: TextStyle(fontSize: 11, color: Colors.yellow)),
      ],
    );
  }
}
