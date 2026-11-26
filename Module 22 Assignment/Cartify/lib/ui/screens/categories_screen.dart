import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/category_provider.dart';
import 'package:cartify/providers/navigation_provider.dart';
import 'package:cartify/ui/screens/product_list_screen.dart';
import 'package:cartify/ui/widgets/category_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: context.read<NavigationProvider>().goHome,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: const Text('Categories'),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: categoryProvider.loadCategories,
        child: categoryProvider.isLoading && categoryProvider.categories.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : categoryProvider.categories.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              categoryProvider.errorMessage ??
                                  'No categories found',
                              style: const TextStyle(
                                  color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: categoryProvider.loadCategories,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: categoryProvider.categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final category = categoryProvider.categories[index];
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
      ),
    );
  }
}
