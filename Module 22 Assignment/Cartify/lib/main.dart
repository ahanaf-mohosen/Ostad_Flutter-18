import 'package:cartify/app/app_theme.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/data/services/auth_service.dart';
import 'package:cartify/data/services/brand_service.dart';
import 'package:cartify/data/services/cart_service.dart';
import 'package:cartify/data/services/category_service.dart';
import 'package:cartify/data/services/product_service.dart';
import 'package:cartify/data/services/review_service.dart';
import 'package:cartify/data/services/slide_service.dart';
import 'package:cartify/data/services/wishlist_service.dart';
import 'package:cartify/providers/auth_provider.dart';
import 'package:cartify/providers/brand_provider.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/category_provider.dart';
import 'package:cartify/providers/navigation_provider.dart';
import 'package:cartify/providers/product_provider.dart';
import 'package:cartify/providers/review_provider.dart';
import 'package:cartify/providers/slide_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CartifyApp());
}

class CartifyApp extends StatelessWidget {
  CartifyApp({
    super.key,
    NetworkCaller? networkCaller,
    this.home,
  }) : networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller networkCaller;
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    final authProvider = AuthProvider(AuthService(networkCaller));
    networkCaller.setUnauthorizedHandler(() {
      authProvider.handleUnauthorized();
    });

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(
          create: (_) => SlideProvider(SlideService(networkCaller)),
        ),
        ChangeNotifierProvider(
          create: (_) => CategoryProvider(CategoryService(networkCaller)),
        ),
        ChangeNotifierProvider(
          create: (_) => BrandProvider(BrandService(networkCaller)),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductService(networkCaller)),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(CartService(networkCaller)),
        ),
        ChangeNotifierProvider(
          create: (_) => WishListProvider(WishListService(networkCaller)),
        ),
        ChangeNotifierProvider(
          create: (_) => ReviewProvider(ReviewService(networkCaller)),
        ),
      ],
      child: MaterialApp(
        title: 'Cartify',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: home ?? const SplashScreen(),
      ),
    );
  }
}
