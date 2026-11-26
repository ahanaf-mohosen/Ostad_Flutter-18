import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/auth_provider.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/navigation_provider.dart';
import 'package:cartify/ui/screens/auth/login_screen.dart';
import 'package:cartify/ui/screens/auth/signup_screen.dart';
import 'package:cartify/ui/screens/checkout/checkout_screen.dart';
import 'package:cartify/ui/widgets/auth_required_view.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:cartify/ui/widgets/network_image_box.dart';
import 'package:cartify/ui/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _requestedInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requestedInitialLoad) {
      _requestedInitialLoad = true;
      if (context.read<AuthProvider>().isLoggedIn) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.read<CartProvider>().loadCart();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: context.read<NavigationProvider>().goHome,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: const Text('Cart'),
      ),
      body: !auth.isLoggedIn || cart.requiresAuth
          ? AuthRequiredView(
              title: 'Sign in to view your Cart',
              subtitle:
                  'Your shopping cart is synced with your account. Sign in or create an account to continue.',
              icon: Icons.shopping_basket_outlined,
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
              onRefresh: cart.loadCart,
              child: cart.isLoading && cart.items.isEmpty
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    )
                  : cart.items.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.shopping_cart_outlined,
                                    size: 60,
                                    color: AppColors.textMuted,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Your cart is empty',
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
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: cart.items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = cart.items[index];
                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(
                                    color: AppColors.cardBorder),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 82,
                                      height: 82,
                                      child: NetworkImageBox(
                                        imageUrl: item.product.primaryPhoto,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.product.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                onPressed: () async {
                                                  final fb =
                                                      await cart.removeItem(
                                                    item.id,
                                                  );
                                                  if (!context.mounted) return;
                                                  await handleActionFeedback(
                                                    context,
                                                    fb,
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  color: AppColors.danger,
                                                  size: 20,
                                                ),
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                            ],
                                          ),
                                          if (item.color != null ||
                                              item.size != null)
                                            Text(
                                              [
                                                if (item.color != null)
                                                  'Color: ${item.color}',
                                                if (item.size != null)
                                                  'Size: ${item.size}',
                                              ].join('  •  '),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '৳${item.lineTotal.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              QuantityStepper(
                                                quantity: item.quantity,
                                                onIncrement: () =>
                                                    cart.updateQuantityLocally(
                                                  item.id,
                                                  item.quantity + 1,
                                                ),
                                                onDecrement: () =>
                                                    cart.updateQuantityLocally(
                                                  item.id,
                                                  item.quantity - 1,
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
                          },
                        ),
            ),
      bottomNavigationBar: (!auth.isLoggedIn || cart.requiresAuth || cart.items.isEmpty)
          ? null
          : SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Price',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          '৳${cart.totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 140,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          );
                        },
                        child: const Text('Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
