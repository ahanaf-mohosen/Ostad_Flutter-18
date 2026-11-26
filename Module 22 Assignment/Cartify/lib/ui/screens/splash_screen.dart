import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/auth_provider.dart';
import 'package:cartify/providers/brand_provider.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/category_provider.dart';
import 'package:cartify/providers/product_provider.dart';
import 'package:cartify/providers/slide_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/main_bottom_nav_screen.dart';
import 'package:cartify/ui/widgets/cartify_logo.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.delay = const Duration(milliseconds: 1400),
  });

  final Duration delay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final auth = context.read<AuthProvider>();
    final slides = context.read<SlideProvider>();
    final categories = context.read<CategoryProvider>();
    final brands = context.read<BrandProvider>();
    final products = context.read<ProductProvider>();
    final cart = context.read<CartProvider>();
    final wishlist = context.read<WishListProvider>();

    await auth.restoreSession();

    // Preload public catalog and, if signed in, protected user lists.
    unawaitedAll([
      slides.loadSlides(),
      categories.loadCategories(),
      brands.loadBrands(),
      products.loadProducts(),
      if (auth.isLoggedIn) ...[
        cart.loadCart(),
        wishlist.loadWishlist(),
      ],
    ]);

    await Future<void>.delayed(widget.delay);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainBottomNavScreen()),
    );
  }

  void unawaitedAll(List<Future<void>> futures) {
    for (final f in futures) {
      f.ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Spacer(),
              CartifyLogo(centered: true, iconSize: 54, fontSize: 34),
              SizedBox(height: 10),
              Text(
                'Shop Smart. Shop Easy.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Spacer(),
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
