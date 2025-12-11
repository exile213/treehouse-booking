import 'package:flutter/material.dart';
import '../models/treehouse_model.dart';
import '../services/cart_service.dart';
import '../services/user_service.dart';
import '../utils/app_colors.dart';
import 'booking_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TreehouseDetailScreen extends StatefulWidget {
  final TreehouseModel treehouse;
  final bool isRealtimeDb;

  const TreehouseDetailScreen({
    super.key,
    required this.treehouse,
    required this.isRealtimeDb,
  });

  @override
  State<TreehouseDetailScreen> createState() => _TreehouseDetailScreenState();
}

class _TreehouseDetailScreenState extends State<TreehouseDetailScreen>
    with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  bool _isAdmin = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkAdminStatus();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkAdminStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final isAdmin = await _userService.isAdmin(user.uid);
      setState(() {
        _isAdmin = isAdmin;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Details'),
        backgroundColor: AppColors.lightPurple,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.purpleAccent,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withOpacity(0.7),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Review'),
            Tab(text: 'Gallery'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(context, userId),
          _buildReviewTab(),
          _buildGalleryTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, String? userId) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main Image
          _buildMainImage(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.treehouse.name,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppColors.darkPurple,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.treehouse.available
                            ? Colors.green
                            : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.treehouse.available ? 'Available' : 'Unavailable',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${widget.treehouse.price.toStringAsFixed(2)} per night',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.purpleAccent,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.darkPurple,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.treehouse.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.people, color: AppColors.purpleAccent),
                    const SizedBox(width: 8),
                    Text(
                      'Capacity: ${widget.treehouse.capacity} guests',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
                if (widget.treehouse.amenities.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Amenities',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.darkPurple,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.treehouse.amenities.map((amenity) {
                      return Chip(
                        label: Text(amenity),
                        avatar: const Icon(Icons.check_circle, size: 18, color: AppColors.purpleAccent),
                        backgroundColor: AppColors.lightPurple.withOpacity(0.3),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 24),
                // Only show cart/buy buttons for regular users, not admins
                if (widget.treehouse.available && userId != null && !_isAdmin) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final cartService = CartService();
                            try {
                              await cartService.addTreehouseToCart(
                                  userId, widget.treehouse);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Added to cart'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: ${e.toString()}'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text('Add to Cart'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: AppColors.purpleAccent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingScreen(
                                  treehouse: widget.treehouse,
                                  userId: userId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.shopping_bag),
                          label: const Text('Book Now'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: AppColors.purpleAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightPurple.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.purpleAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Data from ${widget.isRealtimeDb ? "Realtime Database" : "Firestore"}',
                          style: const TextStyle(color: AppColors.darkPurple),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main Image
          _buildMainImage(),
          // Overall Rating
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF8D6E63), // Dark brown
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Icon(
                  Icons.star,
                  color: index < 4 ? AppColors.white : AppColors.white.withOpacity(0.3),
                  size: 32,
                );
              }),
            ),
          ),
          // Reviews List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildReviewItem('Michelle', 'Overall the place is nice. Very pleasant to work in this co-working space.', 9.99),
                const SizedBox(height: 16),
                _buildReviewItem('Sara', 'Overall the place is nice. Very pleasant to work in this co-working space.', 4.99),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String name, String review, double price) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightPurple),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.home, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.darkPurple,
                      ),
                    ),
                    Text(
                      review,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.purpleAccent,
                  fontSize: 16,
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return const Icon(
                    Icons.star,
                    color: AppColors.purpleAccent,
                    size: 16,
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGalleryTab() {
    final images = widget.treehouse.images.isNotEmpty
        ? widget.treehouse.images
        : ['', '', '', ''];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main Image
          _buildMainImage(),
          // Image Grid
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemCount: 4,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: images.length > index && images[index].isNotEmpty
                      ? Image.network(
                          images[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildPlaceholderImage(),
                        )
                      : _buildPlaceholderImage(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainImage() {
    final mainImage = widget.treehouse.images.isNotEmpty
        ? widget.treehouse.images.first
        : '';

    return Container(
      height: 300,
      width: double.infinity,
      child: mainImage.isNotEmpty
          ? Image.network(
              mainImage,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildPlaceholderImage(),
            )
          : _buildPlaceholderImage(),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 300,
      width: double.infinity,
      color: AppColors.lightPurple.withOpacity(0.3),
      child: const Icon(
        Icons.home,
        size: 100,
        color: AppColors.purpleAccent,
      ),
    );
  }
}




