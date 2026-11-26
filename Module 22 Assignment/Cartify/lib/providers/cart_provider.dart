import 'package:cartify/data/models/cart_item_model.dart';
import 'package:cartify/data/services/cart_service.dart';
import 'package:flutter/foundation.dart';

class ActionFeedback {
  const ActionFeedback({
    required this.isSuccess,
    required this.message,
    this.requiresAuth = false,
  });

  final bool isSuccess;
  final String message;
  final bool requiresAuth;
}

class CartProvider extends ChangeNotifier {
  CartProvider(this._cartService);

  final CartService _cartService;

  bool _isLoading = false;
  bool _requiresAuth = false;
  String? _errorMessage;
  List<CartItemModel> _items = const [];

  bool get isLoading => _isLoading;
  bool get requiresAuth => _requiresAuth;
  String? get errorMessage => _errorMessage;
  List<CartItemModel> get items => _items;

  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.lineTotal);

  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    _requiresAuth = false;
    notifyListeners();

    final result = await _cartService.fetchCartItems();
    _isLoading = false;
    if (result.isSuccess && result.data != null) {
      _items = result.data!;
    } else if (result.isUnauthorized) {
      _requiresAuth = true;
      _items = const [];
    } else {
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  Future<ActionFeedback> addToCart({
    required String productId,
    int quantity = 1,
    String? color,
    String? size,
  }) async {
    final result = await _cartService.addToCart(
      productId: productId,
      quantity: quantity,
      color: color,
      size: size,
    );
    if (result.isUnauthorized) {
      _requiresAuth = true;
      notifyListeners();
      return const ActionFeedback(
        isSuccess: false,
        message: 'Please sign in to add items to your cart.',
        requiresAuth: true,
      );
    }
    if (result.isSuccess) {
      await loadCart();
      return const ActionFeedback(
        isSuccess: true,
        message: 'Added to cart!',
      );
    }
    return ActionFeedback(
      isSuccess: false,
      message: result.errorMessage ?? 'Could not add item to cart.',
    );
  }

  void updateQuantityLocally(String cartItemId, int newQuantity) {
    if (newQuantity < 1) return;
    _items = _items
        .map((item) =>
            item.id == cartItemId ? item.copyWith(quantity: newQuantity) : item)
        .toList();
    notifyListeners();
  }

  Future<ActionFeedback> removeItem(String cartItemId) async {
    final result = await _cartService.deleteCartItem(cartItemId);
    if (result.isUnauthorized) {
      _requiresAuth = true;
      notifyListeners();
      return const ActionFeedback(
        isSuccess: false,
        message: 'Session expired. Please sign in again.',
        requiresAuth: true,
      );
    }
    if (result.isSuccess) {
      _items = _items.where((i) => i.id != cartItemId).toList();
      notifyListeners();
      return const ActionFeedback(
        isSuccess: true,
        message: 'Removed from cart.',
      );
    }
    return ActionFeedback(
      isSuccess: false,
      message: result.errorMessage ?? 'Could not remove item.',
    );
  }

  void clearLocalCart() {
    _items = const [];
    _requiresAuth = false;
    _errorMessage = null;
    notifyListeners();
  }
}
