import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/auth_provider.dart';
import 'package:cartify/providers/navigation_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/auth/login_screen.dart';
import 'package:cartify/ui/screens/auth/signup_screen.dart';
import 'package:cartify/ui/screens/product_details_screen.dart';
import 'package:cartify/ui/widgets/auth_required_view.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:cartify/ui/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  bool _requestedInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requestedInitialLoad) {
      _requestedInitialLoad = true;
      if (context.read<AuthProvider>().isLoggedIn) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.read<WishListProvider>().loadWishlist();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final wish = context.watch<WishListProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: context.read<NavigationProvider>().goHome,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: const Text('Wish List'),
      ),
      body: !auth.isLoggedIn || wish.requiresAuth
          ? AuthRequiredView(
              title: 'Sign in to view your Wishlist',
              subtitle:
                  'Save your favorite items across sessions by signing in to your Cartify account.',
              icon: Icons.card_giftcard_rounded,
              onSignIn: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                );
              },
              onSignUp: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SignUpScreen()),
                );
              },
            )
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: wish.loadWishlist,
              child: wish.isLoading && wish.items.isEmpty
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    )
                  : wish.items.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.favorite_border_rounded,
                                    size: 60,
                                    color: AppColors.textMuted,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'No saved items yet',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: wish.items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (context, index) {
                            final item = wish.items[index];
                            return ProductCard(
                              width: null,
                              product: item.product,
                              isWishlisted: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ProductDetailsScreen(
                                      product: item.product,
                                    ),
                                  ),
                                );
                              },
                              onToggleWishlist: () async {
                                final fb = await wish.removeItem(item.id);
                                if (!context.mounted) return;
                                await handleActionFeedback(context, fb);
                              },
                            );
                          },
                        ),
            ),
    );
  }
}
