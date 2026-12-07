import 'package:campusly/screens/market/seller/seller_profile_screen.dart';
import 'package:campusly/screens/messages/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:campusly/models/market_product.dart';
import '../../../config/app_colors.dart';

class ProductDetailsSheet extends StatefulWidget {
  final MarketProduct product;
  final List<MarketProduct> allProducts;
  const ProductDetailsSheet({
    super.key,
    required this.product,
    required this.allProducts,
  });

  @override
  State<ProductDetailsSheet> createState() => _ProductDetailsSheetState();
}

class _ProductDetailsSheetState extends State<ProductDetailsSheet> {
  late bool isSaved;

  // final List<MarketProduct> allProducts;
  @override
  void initState() {
    super.initState();
    isSaved = widget.product.isSaved;
  }

  void _toggleSaved() {
    setState(() {
      isSaved = !isSaved;
      widget.product.isSaved = isSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // DRAG INDICATOR
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Product Details',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // PRODUCT IMAGE
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: product.color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Actual product image
                        product.imageUrl != null && product.imageUrl!.isNotEmpty
                            ? Image.network(
                                product.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildImageFallback(product);
                                },
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;

                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                      strokeWidth: 2,
                                    ),
                                  );
                                },
                              )
                            : _buildImageFallback(product),

                        // FEATURED BADGE
                        if (product.featured)
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'FEATURED',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                          ),

                        // SAVE BUTTON
                        Positioned(
                          top: 12,
                          right: 12,
                          child: GestureDetector(
                            onTap: _toggleSaved,
                            child: Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: 0.85,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isSaved
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isSaved
                                    ? AppColors.primary
                                    : Colors.white,
                                size: 21,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // CATEGORY AND CONDITION
                Row(
                  children: [
                    _buildTag(product.category),
                    const SizedBox(width: 8),
                    _buildTag(product.condition),
                  ],
                ),

                const SizedBox(height: 14),

                // PRODUCT NAME
                Text(
                  product.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 8),

                // PRICE
                Text(
                  product.formattedPrice,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 28),

                // PRODUCT INFORMATION
                _buildSectionTitle('Product Information'),

                const SizedBox(height: 18),

                _buildInfoRow(
                  Icons.category_outlined,
                  'Category',
                  product.category,
                ),

                _buildInfoRow(
                  Icons.inventory_2_outlined,
                  'Condition',
                  product.condition,
                ),

                _buildInfoRow(
                  Icons.location_on_outlined,
                  'Location',
                  product.location,
                ),

                const SizedBox(height: 18),

                // SELLER INFORMATION
                _buildSectionTitle('Seller Information'),

                const SizedBox(height: 16),

                GestureDetector(
                  onTap: () {
                    final navigator = Navigator.of(context);

                    // Close the product details sheet first.
                    navigator.pop();

                    // Then open the seller profile.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SellerProfileScreen(
                          sellerId: product.sellerId,
                          sellerName: product.seller,
                          location: product.location,
                          products: widget.allProducts,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.15,
                          ),
                          child: const Icon(
                            Icons.person_outline,
                            color: AppColors.primary,
                            size: 25,
                          ),
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.seller,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 5),

                              const Text(
                                'Campus Seller',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Icon(
                          Icons.verified,
                          color: Color(0xFF4CAF50),
                          size: 21,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // CONTACT SELLER BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            conversation: {
                              'name': product.seller,
                              'message': '',
                              'time': 'Now',
                              'unread': 0,
                              'online': false,
                              'product': product.name,
                              'initials': product.seller
                                  .split(' ')
                                  .map((part) => part[0])
                                  .take(2)
                                  .join()
                                  .toUpperCase(),
                              'color': product.color,
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline, size: 19),
                    label: const Text(
                      'Contact Seller',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // IMAGE FALLBACK
  Widget _buildImageFallback(MarketProduct product) {
    return Center(child: Icon(product.icon, size: 90, color: product.color));
  }

  // SECTION TITLE
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // TAG
  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // INFORMATION ROW
  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 20),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
