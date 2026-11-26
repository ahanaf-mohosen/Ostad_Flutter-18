import 'package:cartify/app/app_colors.dart';
import 'package:cartify/data/models/product_model.dart';
import 'package:cartify/providers/auth_provider.dart';
import 'package:cartify/providers/brand_provider.dart';
import 'package:cartify/providers/category_provider.dart';
import 'package:cartify/providers/navigation_provider.dart';
import 'package:cartify/providers/product_provider.dart';
import 'package:cartify/providers/slide_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/auth/login_screen.dart';
import 'package:cartify/ui/screens/auth/profile_screen.dart';
import 'package:cartify/ui/screens/brands_screen.dart';
import 'package:cartify/ui/screens/product_details_screen.dart';
import 'package:cartify/ui/screens/product_list_screen.dart';
import 'package:cartify/ui/widgets/brand_card.dart';
import 'package:cartify/ui/widgets/cartify_logo.dart';
import 'package:cartify/ui/widgets/category_card.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:cartify/ui/widgets/home_carousel_slider.dart';
import 'package:cartify/ui/widgets/product_card.dart';
import 'package:cartify/ui/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final slides = context.read<SlideProvider>();
      final categories = context.read<CategoryProvider>();
      final brands = context.read<BrandProvider>();
      final products = context.read<ProductProvider>();
      if (slides.slides.isEmpty && !slides.isLoading) slides.loadSlides();
      if (categories.categories.isEmpty && !categories.isLoading) {
        categories.loadCategories();
      }
      if (brands.brands.isEmpty && !brands.isLoading) brands.loadBrands();
      if (products.allProducts.isEmpty && !products.isLoading) {
        products.loadProducts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      context.read<SlideProvider>().loadSlides(),
      context.read<CategoryProvider>().loadCategories(),
      context.read<BrandProvider>().loadBrands(),
      context.read<ProductProvider>().loadProducts(),
    ]);
  }

  void _openProductDetails(ProductModel product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsScreen(product: product),
      ),
    );
  }

  Future<void> _toggleWishlist(ProductModel product) async {
    final feedback =
        await context.read<WishListProvider>().toggleWishlist(product.id);
    if (!mounted) return;
    await handleActionFeedback(context, feedback);
  }

  void _showSupportDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Customer Support'),
        content: const Text(
          'Need help with an order?\nSupport Hours: 9:00 AM - 10:00 PM\nEmail: support@cartify.app',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.local_offer_outlined, color: AppColors.primary),
              title: Text('New Season Deals Live!'),
              subtitle: Text('Save up to 30% on featured electronics and books.'),
            ),
            ListTile(
              leading: Icon(Icons.verified_outlined, color: AppColors.accentAmber),
              title: Text('Welcome to Cartify'),
              subtitle: Text('Sign in to sync your cart and wishlist items.'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slideProvider = context.watch<SlideProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final brandProvider = context.watch<BrandProvider>();
    final productProvider = context.watch<ProductProvider>();
    final wishlistProvider = context.watch<WishListProvider>();
    final authProvider = context.watch<AuthProvider>();
    final navProvider = context.read<NavigationProvider>();

    final products = productProvider.products;

    return Scaffold(
      appBar: AppBar(
        title: const CartifyLogo(),
        actions: [
          _HeaderIconButton(
            icon: authProvider.isLoggedIn
                ? Icons.person_rounded
                : Icons.person_outline_rounded,
            tooltip: authProvider.isLoggedIn ? 'Profile' : 'Sign In',
            badgeColor: authProvider.isLoggedIn ? AppColors.success : null,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => authProvider.isLoggedIn
                      ? const ProfileScreen()
                      : const LoginScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          _HeaderIconButton(
            icon: Icons.call_outlined,
            tooltip: 'Support',
            onTap: _showSupportDialog,
          ),
          const SizedBox(width: 6),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            onTap: _showNotificationsSheet,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refreshAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _searchController,
              onChanged: productProvider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: productProvider.searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          productProvider.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close, size: 18),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            HomeCarouselSlider(
              slides: slideProvider.slides,
              isLoading: slideProvider.isLoading,
              onBuyNow: (slide) {
                if (slide.brandId != null && slide.brandId!.isNotEmpty) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductListScreen(
                        title: slide.description.isNotEmpty
                            ? slide.description
                            : 'Featured Deals',
                        brandId: slide.brandId,
                      ),
                    ),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProductListScreen(title: 'Featured Deals'),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'All Categories',
              onSeeAll: navProvider.goCategories,
            ),
            const SizedBox(height: 12),
            _buildCategoryStrip(categoryProvider),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Brands',
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const BrandsScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildBrandStrip(brandProvider),
            const SizedBox(height: 20),
            SectionHeader(
              title: productProvider.searchQuery.isEmpty
                  ? 'Popular'
                  : 'Search Results',
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProductListScreen(title: 'All Products'),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildProductStrip(
              products: products,
              isLoading: productProvider.isLoading,
              errorMessage: productProvider.errorMessage,
              wishlistProvider: wishlistProvider,
            ),
            if (products.length > 3 && productProvider.searchQuery.isEmpty) ...[
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Products',
                onSeeAll: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProductListScreen(title: 'All Products'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildProductStrip(
                products: products.reversed.toList(),
                isLoading: false,
                errorMessage: null,
                wishlistProvider: wishlistProvider,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryStrip(CategoryProvider provider) {
    if (provider.isLoading && provider.categories.isEmpty) {
      return const SizedBox(
        height: 92,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (provider.categories.isEmpty) {
      return _EmptyRetryRow(
        message: provider.errorMessage ?? 'No categories available',
        onRetry: provider.loadCategories,
      );
    }
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: provider.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = provider.categories[index];
          return CategoryCard(
            category: category,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductListScreen(
                    title: category.title,
                    categoryId: category.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBrandStrip(BrandProvider provider) {
    if (provider.isLoading && provider.brands.isEmpty) {
      return const SizedBox(
        height: 86,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (provider.brands.isEmpty) {
      return _EmptyRetryRow(
        message: provider.errorMessage ?? 'No brands available',
        onRetry: provider.loadBrands,
      );
    }
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: provider.brands.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final brand = provider.brands[index];
          return BrandCard(
            brand: brand,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductListScreen(
                    title: brand.title,
                    brandId: brand.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProductStrip({
    required List<ProductModel> products,
    required bool isLoading,
    required String? errorMessage,
    required WishListProvider wishlistProvider,
  }) {
    if (isLoading && products.isEmpty) {
      return const SizedBox(
        height: 196,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    if (products.isEmpty) {
      return _EmptyRetryRow(
        message: errorMessage ?? 'No matching products found',
        onRetry: () => context.read<ProductProvider>().loadProducts(),
      );
    }
    return SizedBox(
      height: 204,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            isWishlisted: wishlistProvider.isWishlisted(product.id),
            onTap: () => _openProductDetails(product),
            onToggleWishlist: () => _toggleWishlist(product),
          );
        },
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: AppColors.textSecondary),
            ),
            if (badgeColor != null)
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyRetryRow extends StatelessWidget {
  const _EmptyRetryRow({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
