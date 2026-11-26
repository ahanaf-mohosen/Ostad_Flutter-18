import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/brand_provider.dart';
import 'package:cartify/ui/screens/product_list_screen.dart';
import 'package:cartify/ui/widgets/brand_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BrandsScreen extends StatelessWidget {
  const BrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brandProvider = context.watch<BrandProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('All Brands')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: brandProvider.loadBrands,
        child: brandProvider.isLoading && brandProvider.brands.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: brandProvider.brands.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  final brand = brandProvider.brands[index];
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
      ),
    );
  }
}
