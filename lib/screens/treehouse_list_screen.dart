import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/treehouse_model.dart';
import '../services/realtime_db_service.dart';
import '../services/firestore_service.dart';
import '../services/user_service.dart';
import '../services/cart_service.dart';
import '../widgets/treehouse_card.dart';
import '../utils/app_colors.dart';
import 'treehouse_detail_screen.dart';
import 'add_edit_treehouse_screen.dart';
import 'booking_screen.dart';

class TreehouseListScreen extends StatefulWidget {
  const TreehouseListScreen({super.key});

  @override
  State<TreehouseListScreen> createState() => _TreehouseListScreenState();
}

class _TreehouseListScreenState extends State<TreehouseListScreen>
    with SingleTickerProviderStateMixin {
  final RealtimeDatabaseService _realtimeDb = RealtimeDatabaseService();
  final FirestoreService _firestoreService = FirestoreService();
  final UserService _userService = UserService();
  final CartService _cartService = CartService();
  late TabController _tabController;
  bool _isAdmin = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _userId = user.uid;
      });
      final isAdmin = await _userService.isAdmin(user.uid);
      setState(() {
        _isAdmin = isAdmin;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _addToCart(TreehouseModel treehouse) async {
    if (_userId == null) return;

    try {
      await _cartService.addTreehouseToCart(_userId!, treehouse);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${treehouse.name} added to cart'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _buyNow(TreehouseModel treehouse) async {
    if (_userId == null) return;

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingScreen(
            treehouse: treehouse,
            userId: _userId!,
          ),
        ),
      );
    }
  }

  Future<void> _deleteTreehouse(
      TreehouseModel treehouse, bool isRealtimeDb) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Treehouse'),
        content: Text('Are you sure you want to delete ${treehouse.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        if (isRealtimeDb) {
          await _realtimeDb.deleteTreehouse(treehouse.id!);
        } else {
          await _firestoreService.deleteTreehouse(treehouse.id!);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Treehouse deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Treehouses'),
        backgroundColor: AppColors.lightPurple,
        foregroundColor: AppColors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.purpleAccent,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withOpacity(0.7),
          tabs: const [
            Tab(text: 'Realtime DB', icon: Icon(Icons.flash_on)),
            Tab(text: 'Firestore', icon: Icon(Icons.cloud)),
          ],
        ),
        actions: [
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditTreehouseScreen(),
                  ),
                );
              },
              tooltip: 'Add Treehouse',
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Realtime Database Tab
          _buildRealtimeDbList(),
          // Firestore Tab
          _buildFirestoreList(),
        ],
      ),
    );
  }

  Widget _buildRealtimeDbList() {
    return StreamBuilder<List<TreehouseModel>>(
      stream: _realtimeDb.streamTreehouses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final treehouses = snapshot.data ?? [];

        if (treehouses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.home_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No treehouses found'),
                const SizedBox(height: 8),
                Text(
                  'Data updates in real-time',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: treehouses.length,
          itemBuilder: (context, index) {
            final treehouse = treehouses[index];
            return TreehouseCard(
              treehouse: treehouse,
              showAdminActions: _isAdmin,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TreehouseDetailScreen(
                      treehouse: treehouse,
                      isRealtimeDb: true,
                    ),
                  ),
                );
              },
              // Only show cart/buy buttons for regular users, not admins
              onAddToCart: _isAdmin ? null : () => _addToCart(treehouse),
              onBuyNow: _isAdmin ? null : () => _buyNow(treehouse),
              onEdit: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditTreehouseScreen(
                      treehouse: treehouse,
                      isRealtimeDb: true,
                    ),
                  ),
                );
              },
              onDelete: () => _deleteTreehouse(treehouse, true),
            );
          },
        );
      },
    );
  }

  Widget _buildFirestoreList() {
    return StreamBuilder<List<TreehouseModel>>(
      stream: _firestoreService.streamTreehouses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final treehouses = snapshot.data ?? [];

        if (treehouses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.home_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No treehouses found'),
                const SizedBox(height: 8),
                Text(
                  'Data updates in real-time',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: treehouses.length,
          itemBuilder: (context, index) {
            final treehouse = treehouses[index];
            return TreehouseCard(
              treehouse: treehouse,
              showAdminActions: _isAdmin,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TreehouseDetailScreen(
                      treehouse: treehouse,
                      isRealtimeDb: false,
                    ),
                  ),
                );
              },
              // Only show cart/buy buttons for regular users, not admins
              onAddToCart: _isAdmin ? null : () => _addToCart(treehouse),
              onBuyNow: _isAdmin ? null : () => _buyNow(treehouse),
              onEdit: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditTreehouseScreen(
                      treehouse: treehouse,
                      isRealtimeDb: false,
                    ),
                  ),
                );
              },
              onDelete: () => _deleteTreehouse(treehouse, false),
            );
          },
        );
      },
    );
  }
}




