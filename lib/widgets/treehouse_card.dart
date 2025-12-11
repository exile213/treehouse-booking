import 'package:flutter/material.dart';
import '../models/treehouse_model.dart';
import '../utils/app_colors.dart';
import 'package:intl/intl.dart';

class TreehouseCard extends StatelessWidget {
  final TreehouseModel treehouse;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onBuyNow;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showAdminActions;

  const TreehouseCard({
    super.key,
    required this.treehouse,
    this.onTap,
    this.onAddToCart,
    this.onBuyNow,
    this.onEdit,
    this.onDelete,
    this.showAdminActions = false,
  });

  String _getLocation() {
    // Extract location from name or use description
    if (treehouse.name.contains(',')) {
      return treehouse.name;
    }
    return 'City, Street';
  }

  String _getHostName() {
    // Extract host name or use default
    return 'Hosted by ${treehouse.name.split(' ').first}';
  }

  String _getDateRange() {
    // Generate a date range (using current date + 6 days)
    final now = DateTime.now();
    final endDate = now.add(const Duration(days: 6));
    final format = DateFormat('d MMM');
    return '${format.format(now)} - ${format.format(endDate)}';
  }

  double _getRating() {
    // Default rating, could be enhanced with actual rating data
    return 4.9;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with heart icon overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: treehouse.images.isNotEmpty
                      ? Image.network(
                          treehouse.images.first,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildPlaceholderImage(),
                        )
                      : _buildPlaceholderImage(),
                ),
                // Heart icon (favorite)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: AppColors.purpleAccent,
                      size: 20,
                    ),
                  ),
                ),
                // Admin actions overlay
                if (showAdminActions)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.edit, size: 18),
                            color: Colors.blue,
                            onPressed: onEdit,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.delete, size: 18),
                            color: Colors.red,
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getLocation(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  const SizedBox(height: 4),
                    Text(
                      _getHostName(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getDateRange(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${treehouse.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.purpleAccent,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: AppColors.purpleAccent,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getRating().toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkPurple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Add to cart and buy buttons (only for non-admin users)
                  if (!showAdminActions && (onAddToCart != null || onBuyNow != null)) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (onAddToCart != null)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: onAddToCart,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                side: const BorderSide(color: AppColors.purpleAccent),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Add to Cart',
                                style: TextStyle(
                                  color: AppColors.purpleAccent,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        if (onAddToCart != null && onBuyNow != null)
                          const SizedBox(width: 8),
                        if (onBuyNow != null)
                          Expanded(
                            child: ElevatedButton(
                              onPressed: onBuyNow,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.purpleAccent,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Book Now',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 150,
      width: double.infinity,
      color: AppColors.lightPurple.withOpacity(0.3),
      child: const Icon(
        Icons.home,
        size: 60,
        color: AppColors.purpleAccent,
      ),
    );
  }
}




