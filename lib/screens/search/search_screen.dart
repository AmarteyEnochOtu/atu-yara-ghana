import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:atu_farm_products_app/providers/products_provider.dart';
import 'package:atu_farm_products_app/providers/cart_provider.dart';
import 'package:atu_farm_products_app/screens/cart/cart_screen.dart';
import 'package:atu_farm_products_app/screens/product/product_detail_screen.dart';
import 'package:atu_farm_products_app/screens/profile/profile_screen.dart';
import 'package:atu_farm_products_app/screens/home/home_screen.dart';
import '../../utils/page_transitions.dart';
import '../../utils/route_guard.dart';
import '../../widgets/loading_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final Set<String> _favoriteItems = <String>{};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Reset filters when entering search screen to show all products
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductsProvider>(context, listen: false).resetFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RouteGuard.checkAdminAccess(context, Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      appBar: AppBar(
        toolbarHeight: 66.h,
        automaticallyImplyLeading: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        title: Text(
          'Explore',
          style: GoogleFonts.poppins(
            fontSize: 25.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF007E2F),
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16.w),
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: const Color(0xFFDFF1E6),
              shape: BoxShape.circle,
            ),
            child: Consumer<CartProvider>(
              builder: (context, cartProvider, child) {
                return Stack(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.shopping_cart_outlined,
                        color: const Color(0xFF505050),
                        size: 20.w,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          SlidePageRoute(child: const CartScreen()),
                        );
                      },
                    ),
                    if (cartProvider.itemCount > 0)
                      Positioned(
                        right: 8.w,
                        top: 8.h,
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF007E2F),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          constraints: BoxConstraints(
                            minWidth: 16.w,
                            minHeight: 16.h,
                          ),
                          child: Text(
                            '${cartProvider.itemCount}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: const Color(0xFFFDFDFD),
          padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 16.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFDFD),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: TextFormField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search..',
                      hintStyle: GoogleFonts.poppins(
                        color: const Color(0xFF939393),
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.w),
                        child: Icon(
                          Icons.search,
                          color: const Color(0xFF505050),
                          size: 22.w,
                        ),
                      ),
                      filled: false,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.r),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.r),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.r),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 3.h,
                      ),
                    ),
                    onChanged: (value) {
                      Provider.of<ProductsProvider>(context, listen: false)
                          .setSearchQuery(value);
                    },
                  ),
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Categories',
                      style: GoogleFonts.poppins(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF505050),
                      ),
                    ),
                    Text(
                      'View all',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF505050),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15.h),
                Consumer<ProductsProvider>(
                  builder: (context, productsProvider, child) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCategoryItemSimple(
                            'All',
                            Icons.grid_view,
                            productsProvider.selectedCategory == 'All' ? 0xFF007E2F : 0xFFDFF1E6,
                            isSelected: productsProvider.selectedCategory == 'All',
                            onTap: () => productsProvider.setCategory('All'),
                          ),
                          SizedBox(width: 12.w),
                          ...productsProvider.categories.map((category) {
                            bool isSelected = productsProvider.selectedCategory == category.name;
                            return Padding(
                              padding: EdgeInsets.only(right: 12.w),
                              child: _buildCategoryItemWithImage(
                                category.name,
                                category.imageUrl,
                                isSelected ? 0xFF007E2F : 0xFFDFF1E6,
                                isSelected: isSelected,
                                onTap: () => productsProvider.setCategory(category.name),
                              ),
                            );
                          }),
                          if (productsProvider.categories.isEmpty) ...[
                            _buildCategoryItem(
                              'Vegetables',
                              Icons.eco,
                              0xFFDFF1E6,
                              onTap: () => productsProvider.setCategory('Vegetables'),
                            ),
                            SizedBox(width: 12.w),
                            _buildCategoryItem(
                              'Fruits',
                              Icons.apple,
                              0xFFDFF1E6,
                              onTap: () => productsProvider.setCategory('Fruits'),
                            ),
                            SizedBox(width: 12.w),
                            _buildCategoryItem(
                              'Grains',
                              Icons.grain,
                              0xFFDFF1E6,
                              onTap: () => productsProvider.setCategory('Grains'),
                            ),
                            SizedBox(width: 12.w),
                            _buildCategoryItem(
                              'Dairy',
                              Icons.local_drink,
                              0xFFDFF1E6,
                              onTap: () => productsProvider.setCategory('Dairy'),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: 20.h),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15.r),
                    child: Image.asset(
                      'assets/images/banner2.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                Consumer<ProductsProvider>(
                  builder: (context, productsProvider, child) {
                    if (productsProvider.isLoading) {
                      return const LoadingWidget(
                        message: "Searching for fresh products...",
                      );
                    }

                    if (productsProvider.products.isEmpty) {
                      return EmptyProductsWidget(
                        title: productsProvider.searchQuery.isNotEmpty 
                            ? 'No products match "${productsProvider.searchQuery}"'
                            : productsProvider.selectedCategory != 'All'
                                ? 'No products in ${productsProvider.selectedCategory}'
                                : 'No products available',
                        subtitle: productsProvider.searchQuery.isNotEmpty || productsProvider.selectedCategory != 'All'
                            ? 'Try adjusting your search or browse different categories'
                            : 'Fresh farm products will appear here when they become available',
                        icon: productsProvider.searchQuery.isNotEmpty 
                            ? Icons.search_off 
                            : Icons.inventory_2_outlined,
                        onRetry: productsProvider.searchQuery.isNotEmpty || productsProvider.selectedCategory != 'All' 
                            ? () {
                                _searchController.clear();
                                productsProvider.resetFilters();
                              }
                            : null,
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 16.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemCount: productsProvider.products.length,
                      itemBuilder: (context, index) {
                        final product = productsProvider.products[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              ScalePageRoute(
                                child: ProductDetailScreen(product: product),
                              ),
                            );
                          },
                          child: _buildProductCard(product, context),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  icon: Icons.home,
                  label: 'Home',
                  isSelected: false,
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      FadePageRoute(child: const HomeScreen()),
                    );
                  },
                ),
                _buildNavItem(
                  icon: Icons.explore,
                  label: 'Explore',
                  isSelected: true,
                  onTap: () {
                    // Already on explore
                  },
                ),
                _buildNavItem(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Cart',
                  isSelected: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      SlidePageRoute(child: const CartScreen()),
                    );
                  },
                ),
                _buildNavItem(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  isSelected: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      CustomPageRoute(child: const ProfileScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  Widget _buildCategoryItem(
    String name, 
    IconData icon, 
    int backgroundColor, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: Color(backgroundColor),
          borderRadius: BorderRadius.circular(40.r),
          border: isSelected 
              ? Border.all(color: const Color(0xFF007E2F), width: 2)
              : Border.all(color: Colors.transparent, width: 2), // Transparent border to maintain size
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF007E2F) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon, 
                color: isSelected ? Colors.white : const Color(0xFF007E2F), 
                size: 18.w,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF505050),
              ),
            ),
            SizedBox(width: 10.w),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItemWithImage(
    String name, 
    String? imageUrl, 
    int backgroundColor, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: Color(backgroundColor),
          borderRadius: BorderRadius.circular(40.r),
        ),
        child: Row(
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        width: 35.w,
                        height: 35.w,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 35.w,
                          height: 35.w,
                          color: Colors.grey.shade200,
                          child: SizedBox(
                            width: 15.w,
                            height: 15.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF007E2F)),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Icon(
                          _getCategoryIcon(name),
                          color: const Color(0xFF007E2F),
                          size: 18.w,
                        ),
                      )
                    : Icon(
                        _getCategoryIcon(name),
                        color: const Color(0xFF007E2F),
                        size: 18.w,
                      ),
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF505050),
              ),
            ),
            SizedBox(width: 10.w),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItemSimple(
    String name, 
    IconData icon, 
    int backgroundColor, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: Color(backgroundColor),
          borderRadius: BorderRadius.circular(40.r),
        ),
        child: Row(
          children: [
            Container(
              width: 35.w,
              height: 35.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFF007E2F),
                size: 18.w,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF505050),
              ),
            ),
            SizedBox(width: 10.w),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(product, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
                    child:
                        product.imageUrl != null && product.imageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: product.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade200,
                              child: Center(
                                child: SizedBox(
                                  width: 30.w,
                                  height: 30.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF007E2F)),
                                  ),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey.shade200,
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey.shade400,
                                size: 40.w,
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.grey.shade200,
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                              size: 40.w,
                            ),
                          ),
                  ),
                ),
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_favoriteItems.contains(product.id)) {
                          _favoriteItems.remove(product.id);
                        } else {
                          _favoriteItems.add(product.id);
                        }
                      });
                    },
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _favoriteItems.contains(product.id) 
                            ? Icons.favorite 
                            : Icons.favorite_border,
                        color: _favoriteItems.contains(product.id) 
                            ? Colors.red 
                            : const Color(0xFF505050),
                        size: 18.w,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF505050),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'GHS ${product.price}',
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF505050),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        flex: 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 14.w),
                            SizedBox(width: 2.w),
                            Flexible(
                              child: Text(
                                '4.5',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF888888),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Flexible(
                    child: SizedBox(
                      width: double.infinity,
                      height: 28.h,
                      child: ElevatedButton(
                        onPressed: () {
                          // Add to cart functionality
                          Provider.of<CartProvider>(context, listen: false)
                              .addToCart(product, 1);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007E2F),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'Add to Cart',
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF007E2F)
                  : const Color(0xFF939393),
              size: 24.w,
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? const Color(0xFF007E2F)
                    : const Color(0xFF939393),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'vegetables':
        return Icons.eco;
      case 'fruits':
        return Icons.apple;
      case 'grains':
        return Icons.grain;
      case 'dairy':
        return Icons.local_drink;
      case 'meat':
        return Icons.lunch_dining;
      case 'beverages':
        return Icons.local_cafe;
      default:
        return Icons.category;
    }
  }
}