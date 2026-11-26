import 'package:cartify/data/models/product_model.dart';

/// Saved wishlist entry returned by `/api/wishlist`.
class WishlistItemModel {
  const WishlistItemModel({
    required this.id,
    required this.product,
  });

  final String id;
  final ProductModel product;

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    final product = rawProduct is Map<String, dynamic>
        ? ProductModel.fromJson(rawProduct)
        : ProductModel.fromJson(json);

    return WishlistItemModel(
      id: (json['_id'] ?? json['id'] ?? product.id).toString(),
      product: product,
    );
  }
}
