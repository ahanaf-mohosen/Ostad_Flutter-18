import 'package:cartify/data/models/brand_model.dart';
import 'package:cartify/data/models/category_model.dart';

/// Product item returned by `/api/products` and `/api/products/id/:id`.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.photos,
    required this.colors,
    required this.sizes,
    required this.tags,
    required this.currentPrice,
    required this.quantity,
    this.metaDescription,
    this.regularPrice,
    this.brand,
    this.categories = const [],
    this.rating = 4.8,
  });

  final String id;
  final String title;
  final String slug;
  final String description;
  final String? metaDescription;
  final List<String> photos;
  final List<String> colors;
  final List<String> sizes;
  final List<String> tags;
  final double? regularPrice;
  final double currentPrice;
  final int quantity;
  final BrandModel? brand;
  final List<CategoryModel> categories;
  final double rating;

  String get primaryPhoto => photos.isNotEmpty ? photos.first : '';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    BrandModel? parsedBrand;
    final rawBrand = json['brand'];
    if (rawBrand is Map<String, dynamic>) {
      parsedBrand = BrandModel.fromJson(rawBrand);
    }

    final parsedCategories = <CategoryModel>[];
    final rawCats = json['categories'];
    if (rawCats is List) {
      for (final item in rawCats) {
        if (item is Map<String, dynamic>) {
          parsedCategories.add(CategoryModel.fromJson(item));
        }
      }
    }

    List<String> parseStringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }

    double? parseNullableDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return ProductModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Product').toString(),
      slug: (json['slug'] ?? '').toString(),
      metaDescription: json['meta_description']?.toString(),
      description: (json['description'] ?? '').toString(),
      photos: parseStringList(json['photos']),
      colors: parseStringList(json['colors']),
      sizes: parseStringList(json['sizes']),
      tags: parseStringList(json['tags']),
      regularPrice: parseNullableDouble(json['regular_price']),
      currentPrice: parseNullableDouble(json['current_price']) ?? 0.0,
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : int.tryParse('${json['quantity'] ?? 1}') ?? 1,
      brand: parsedBrand,
      categories: parsedCategories,
      rating: parseNullableDouble(json['rating']) ?? 4.8,
    );
  }
}
