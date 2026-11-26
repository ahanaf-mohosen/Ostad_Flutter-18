import 'package:cartify/app/app_colors.dart';
import 'package:cartify/data/models/product_model.dart';
import 'package:cartify/providers/brand_provider.dart';
import 'package:cartify/providers/category_provider.dart';
import 'package:cartify/providers/product_provider.dart';
import 'package:cartify/providers/wishlist_provider.dart';
import 'package:cartify/ui/screens/product_details_screen.dart';
import 'package:cartify/ui/widgets/feedback_helper.dart';
import 'package:cartify/ui/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.title,
    this.brandId,
    this.categoryId,
  });

  final String title;
  final String? brandId;
  final String? categoryId;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool get _hasFilter => widget.brandId != null || widget.categoryId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_hasFilter) {
        context.read<ProductProvider>().loadProductsByFilter(
              brandId: widget.brandId,
              categoryId: widget.categoryId,
            );
        if (widget.brandId != null) {
          context.read<BrandProvider>().loadBrandDetails(widget.brandId!);
        }
        if (widget.categoryId != null) {
          context.read<CategoryProvider>().loadCategoryDetails(widget.categoryId!);
        }
      } else if (context.read<ProductProvider>().allProducts.isEmpty) {
        context.read<ProductProvider>().loadProducts();
      }
    });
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
    final brandDetail = context.watch<BrandProvider>().selectedBrandDetail;
    final categoryDetail =
        context.watch<CategoryProvider>().selectedCategoryDetail;

    final isLoading =
        _hasFilter ? productProvider.isLoadingFiltered : productProvider.isLoading;
    final products =
        _hasFilter ? productProvider.filteredProducts : productProvider.allProducts;

    String? subtitle;
    if (widget.brandId != null &&
        brandDetail?.id == widget.brandId &&
        brandDetail!.description.isNotEmpty) {
      subtitle = brandDetail.description;
    } else if (widget.categoryId != null &&
        categoryDetail?.id == widget.categoryId &&
        categoryDetail!.description.isNotEmpty) {
      subtitle = categoryDetail.description;
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: isLoading && products.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : products.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 56,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          productProvider.errorMessage ??
                              'No products found in ${widget.title}.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            if (_hasFilter) {
                              productProvider.loadProductsByFilter(
                                brandId: widget.brandId,
                                categoryId: widget.categoryId,
                              );
                            } else {
                              productProvider.loadProducts();
                            }
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    if (subtitle != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            width: null,
                            product: product,
                            isWishlisted: wishlistProvider.isWishlisted(product.id),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ProductDetailsScreen(product: product),
                                ),
                              );
                            },
                            onToggleWishlist: () => _toggleWishlist(product),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
