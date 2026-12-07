import 'package:campusly/models/market_product.dart';
import 'package:campusly/screens/market/details/product_details_sheet.dart';
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();

  int _selectedCategory = 0;

  final List<String> _categories = [
    'All',
    'Electronics',
    'Books',
    'Fashion',
    'Furniture',
    'Others',
  ];

  final List<MarketProduct> _products = [
    MarketProduct(
      id: 1,
      name: 'HP EliteBook 840 G5',
      price: 28500,
      category: 'Electronics',
      sellerId: 1,
      seller: 'Kevin Mwangi',
      location: 'Machakos University',
      condition: 'Used',
      imageUrl:
      'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=800&q=80',
      icon: Icons.laptop_mac_rounded,
      color: const Color(0xFF38BDF8),
      featured: true,
    ),

    MarketProduct(
      id: 2,
      name: 'Data Structures Textbook',
      price: 850,
      category: 'Books',
      sellerId: 2,
      seller: 'Faith Wanjiku',
      location: 'Machakos University',
      condition: 'Like New',
      imageUrl:
      'https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&w=800&q=80',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFFF59E0B),
    ),

    MarketProduct(
      id: 3,
      name: 'Nike Air Sneakers',
      price: 2500,
      category: 'Fashion',
      sellerId: 3,
      seller: 'Brian Mutua',
      location: 'Machakos',
      condition: 'New',
      imageUrl:
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
      icon: Icons.directions_run_rounded,
      color: const Color(0xFFFB7185),
    ),

    MarketProduct(
      id: 4,
      name: 'Study Desk',
      price: 3500,
      category: 'Furniture',
      sellerId: 4,
      seller: 'Mary Njeri',
      location: 'Machakos',
      condition: 'Used',
      imageUrl:
      'https://images.unsplash.com/photo-1518455027359-f3f8164ba6c7?auto=format&fit=crop&w=800&q=80',
      icon: Icons.desk_rounded,
      color: const Color(0xFF34D399),
    ),

    MarketProduct(
      id: 5,
      name: 'Wireless Headphones',
      price: 1800,
      category: 'Electronics',
      sellerId: 5,
      seller: 'John Kamau',
      location: 'Machakos University',
      condition: 'New',
      imageUrl:
      'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=800&q=80',
      icon: Icons.headphones_rounded,
      color: const Color(0xFF8B7CFF),
      featured: true,
    ),

    MarketProduct(
      id: 6,
      name: 'Calculus Made Easy',
      price: 600,
      category: 'Books',
      sellerId: 6,
      seller: 'Alice Muli',
      location: 'Machakos',
      condition: 'Used',
      imageUrl:
      'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=800&q=80',
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFFF59E0B),
    ),

    MarketProduct(
      id: 7,
      name: 'Campus Backpack',
      price: 1200,
      category: 'Fashion',
      sellerId: 7,
      seller: 'Peter Kimani',
      location: 'Machakos University',
      condition: 'Like New',
      imageUrl:
      'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=800&q=80',
      icon: Icons.backpack_rounded,
      color: const Color(0xFF38BDF8),
    ),

    MarketProduct(
      id: 8,
      name: 'Mini Table Lamp',
      price: 950,
      category: 'Others',
      sellerId: 8,
      seller: 'Sarah Wambui',
      location: 'Machakos',
      condition: 'New',
      imageUrl:
      'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80',
      icon: Icons.lightbulb_outline_rounded,
      color: const Color(0xFFFBBF24),
    ),
  ];

  List<MarketProduct> get _filteredProducts {
    final query = _searchController.text.toLowerCase().trim();

    return _products.where((product) {
      final matchesCategory =
          _selectedCategory == 0 ||
          product.category == _categories[_selectedCategory];

      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.seller.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<MarketProduct> get _featuredProducts =>
      _products.where((product) => product.featured).toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _filteredProducts;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSellDialog,
        backgroundColor: AppColors.primary,
        elevation: 3,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Sell an item',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),

                  const SizedBox(height: 25),

                  _buildSearch(),

                  const SizedBox(height: 25),

                  _buildCategories(),

                  const SizedBox(height: 28),

                  _buildSectionHeader(
                    'Featured listings',
                    'Popular items around campus.',
                  ),

                  const SizedBox(height: 15),

                  _buildFeaturedSection(),

                  const SizedBox(height: 30),

                  _buildSectionHeader(
                    'Explore marketplace',
                    '${filteredProducts.length} items available.',
                  ),

                  const SizedBox(height: 16),

                  _buildProductGrid(filteredProducts),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CAMPUS MARKET',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Marketplace',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Buy, sell and discover great deals.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),

        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            onPressed: _showSavedItems,
            icon: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.textPrimary,
              size: 21,
            ),
          ),
        ),
      ],
    );
  }

  // SEARCH

  Widget _buildSearch() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
        decoration: InputDecoration(
          hintText: 'Search products, books, electronics...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
            size: 21,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                )
              : const Icon(
                  Icons.tune_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  // CATEGORIES

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Categories',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 14),

        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final selected = _selectedCategory == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _categories[index],
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // SECTION HEADER

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  // FEATURED PRODUCTS

  Widget _buildFeaturedSection() {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _featuredProducts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 13),
        itemBuilder: (context, index) {
          final product = _featuredProducts[index];

          return GestureDetector(
            onTap: () => _showProductDetails(product),
            child: Container(
              width: 270,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'FEATURED',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),

                        const SizedBox(height: 13),

                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          product.formattedPrice,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'View listing →',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  Container(
                    height: 105,
                    width: 90,
                    decoration: BoxDecoration(
                      color: product.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty
                          ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(
                              product.icon,
                              color: product.color,
                              size: 45,
                            ),
                          );
                        },
                      )
                          : Center(
                        child: Icon(
                          product.icon,
                          color: product.color,
                          size: 45,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // PRODUCT GRID

  Widget _buildProductGrid(List<MarketProduct> products) {
    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 55),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              color: AppColors.textSecondary,
              size: 45,
            ),

            const SizedBox(height: 12),

            const Text(
              'No products found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Try another search or category.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),

            const SizedBox(height: 15),

            TextButton(
              onPressed: () {
                setState(() {
                  _selectedCategory = 0;
                  _searchController.clear();
                });
              },
              child: const Text(
                'Clear filters',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 13,
        crossAxisSpacing: 12,
        childAspectRatio: 0.69,
      ),
      itemBuilder: (context, index) {
        final product = products[index];

        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(MarketProduct product) {
    return GestureDetector(
      onTap: () => _showProductDetails(product),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PRODUCT IMAGE
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: product.color.withValues(alpha: 0.10),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty
                          ? Image.network(
                        product.imageUrl!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,

                        // Show icon if image fails
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(
                              product.icon,
                              color: product.color,
                              size: 60,
                            ),
                          );
                        },

                        // Loading indicator
                        loadingBuilder:
                            (context, child, loadingProgress) {
                          if (loadingProgress == null) {
                            return child;
                          }

                          return Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: product.color,
                              ),
                            ),
                          );
                        },
                      )
                          : Center(
                        child: Icon(
                          product.icon,
                          color: product.color,
                          size: 60,
                        ),
                      ),
                    ),
                  ),

                  // CONDITION
                  Positioned(
                    top: 9,
                    left: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.condition,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),

                  // SAVE BUTTON
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.75),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: () {
                          setState(() {
                            product.isSaved = !product.isSaved;
                          });
                        },
                        icon: Icon(
                          product.isSaved
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: product.isSaved
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PRODUCT INFORMATION
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    product.formattedPrice,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.textSecondary,
                        size: 12,
                      ),

                      const SizedBox(width: 3),

                      Expanded(
                        child: Text(
                          product.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9,
                          ),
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
  }

  // PRODUCT DETAILS

  void _showProductDetails(MarketProduct product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ProductDetailsSheet(
            product: product,
          allProducts: _products,
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SAVED PRODUCTS

  void _showSavedItems() {
    final savedProducts = _products.where((p) => p.isSaved).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saved items',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 17),

                if (savedProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 35),
                    child: Center(
                      child: Text(
                        'You have not saved any items yet.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                else
                  ...savedProducts.map(
                    (product) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        product.icon,
                        color: product.color,
                        size: 27,
                      ),
                      title: Text(
                        product.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      subtitle: Text(
                        product.formattedPrice,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            product.isSaved = false;
                          });
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // SELL AN ITEM

  void _showSellDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    String selectedCategory = 'Electronics';
    String selectedCondition = 'New';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                15,
                22,
                MediaQuery.of(context).viewInsets.bottom + 25,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        height: 4,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Sell an item',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Create a listing for fellow students.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 23),

                    _formLabel('Product name'),

                    _formField(
                      controller: nameController,
                      hint: 'e.g. HP Laptop',
                    ),

                    const SizedBox(height: 16),

                    _formLabel('Price (KSh)'),

                    _formField(
                      controller: priceController,
                      hint: 'e.g. 1500',
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 16),

                    _formLabel('Category'),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      dropdownColor: AppColors.surface,
                      decoration: _dropdownDecoration(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                      items: _categories
                          .skip(1)
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    _formLabel('Condition'),

                    DropdownButtonFormField<String>(
                      initialValue: selectedCondition,
                      dropdownColor: AppColors.surface,
                      decoration: _dropdownDecoration(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                      items: ['New', 'Like New', 'Used']
                          .map(
                            (condition) => DropdownMenuItem(
                              value: condition,
                              child: Text(condition),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() {
                            selectedCondition = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      height: 51,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final name = nameController.text.trim();
                          final price = double.tryParse(
                            priceController.text.trim(),
                          );

                          if (name.isEmpty || price == null || price <= 0) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Enter a valid product name and price.',
                                ),
                              ),
                            );
                            return;
                          }

                          Navigator.pop(context);

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Listing form completed! Publishing will be available soon.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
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
      },
    ).whenComplete(() {
      nameController.dispose();
      priceController.dispose();
    });
  }

  Widget _formLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _formField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
      decoration: _dropdownDecoration().copyWith(
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}
