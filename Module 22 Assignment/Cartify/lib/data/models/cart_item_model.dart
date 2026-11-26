import 'package:cartify/data/models/product_model.dart';

/// Shopping cart item returned by `/api/cart`.
class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.color,
    this.size,
  });

  final String id;
  final ProductModel product;
  final int quantity;
  final String? color;
  final String? size;

  double get lineTotal => product.currentPrice * quantity;

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      product: product,
      quantity: quantity ?? this.quantity,
      color: color,
      size: size,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    final product = rawProduct is Map<String, dynamic>
        ? ProductModel.fromJson(rawProduct)
        : ProductModel(
            id: (rawProduct ?? '').toString(),
            title: (json['title'] ?? 'Product').toString(),
            slug: '',
            description: '',
            photos: const [],
            colors: const [],
            sizes: const [],
            tags: const [],
            currentPrice: 0,
            quantity: 1,
          );

    final rawQty = json['quantity'];
    final qty = rawQty is num
        ? rawQty.toInt()
        : int.tryParse('${rawQty ?? 1}') ?? 1;

    return CartItemModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      product: product,
      quantity: qty < 1 ? 1 : qty,
      color: json['color']?.toString(),
      size: json['size']?.toString(),
    );
  }
}
