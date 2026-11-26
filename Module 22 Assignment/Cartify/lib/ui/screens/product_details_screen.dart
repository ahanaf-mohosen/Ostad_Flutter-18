import 'package:cartify/app/app_colors.dart';
import 'package:cartify/data/models/product_model.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/providers/product_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/reviews_screen.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:cartify/ui/widgets/network_image_box.dart';
import 'package:cartify/ui/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final ProductModel product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final PageController _pageController = PageController();
  int _currentImage = 0;
  int _quantity = 1;
  String? _selectedColor;
  String? _selectedSize;
  bool _addingToCart = false;

  @override
  void initState() {
    super.initState();
    if (widget.product.colors.isNotEmpty) {
      _selectedColor = widget.product.colors.first;
    }
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<ProductProvider>()
          .loadProductDetails(widget.product.id, fallback: widget.product);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _addToCart(ProductModel product) async {
    setState(() => _addingToCart = true);
    final feedback = await context.read<CartProvider>().addToCart(
          productId: product.id,
          quantity: _quantity,
          color: _selectedColor,
          size: _selectedSize,
        );
    if (!mounted) return;
    setState(() => _addingToCart = false);
    await handleActionFeedback(context, feedback);
  }

  Future<void> _toggleWishlist(ProductModel product) async {
    final feedback =
        await context.read<WishListProvider>().toggleWishlist(product.id);
    if (!mounted) return;
    await handleActionFeedback(context, feedback);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final wishlistProvider = context.watch<WishListProvider>();

    final product = (productProvider.selectedProduct?.id == widget.product.id)
        ? productProvider.selectedProduct!
        : widget.product;

    final photos =
        product.photos.isNotEmpty ? product.photos : <String>[''];
    final isWishlisted = wishlistProvider.isWishlisted(product.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        children: [
          _buildImageGallery(photos),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    QuantityStepper(
                      quantity: _quantity,
                      onIncrement: () => setState(() => _quantity++),
                      onDecrement: () {
                        if (_quantity > 1) setState(() => _quantity--);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.starAmber, size: 19),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReviewsScreen(
                              productId: product.id,
                              productTitle: product.title,
                            ),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Reviews',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => _toggleWishlist(product),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (product.brand != null && product.brand!.title.isNotEmpty)
                      Chip(
                        label: Text(
                          product.brand!.title,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: AppColors.primaryLight,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                if (product.colors.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Color',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: product.colors.map((color) {
                      final selected = _selectedColor == color;
                      return ChoiceChip(
                        label: Text(color),
                        selected: selected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _selectedColor = color),
                      );
                    }).toList(),
                  ),
                ],
                if (product.sizes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Size',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: product.sizes.map((size) {
                      final selected = _selectedSize == size;
                      return ChoiceChip(
                        label: Text(size),
                        selected: selected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _selectedSize = size),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 18),
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description.isNotEmpty
                      ? product.description
                      : 'No additional description provided for this item.',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: const BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Price',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '৳${(product.currentPrice * _quantity).toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      if (product.regularPrice != null &&
                          product.regularPrice! > product.currentPrice) ...[
                        const SizedBox(width: 6),
                        Text(
                          '৳${product.regularPrice!.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 150,
                height: 46,
                child: ElevatedButton(
                  onPressed: _addingToCart ? null : () => _addToCart(product),
                  child: _addingToCart
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Add To Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGallery(List<String> photos) {
    return Container(
      height: 250,
      color: AppColors.surfaceMuted,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: photos.length,
            onPageChanged: (i) => setState(() => _currentImage = i),
            itemBuilder: (_, index) => NetworkImageBox(
              imageUrl: photos[index],
              fit: BoxFit.contain,
              backgroundColor: AppColors.surfaceMuted,
            ),
          ),
          if (photos.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(photos.length, (i) {
                  final active = i == _currentImage;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 14 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
