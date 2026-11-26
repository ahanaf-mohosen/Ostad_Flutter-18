import 'package:cartify/data/models/wishlist_item_model.dart';
import 'package:cartify/data/services/wishlist_service.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:flutter/foundation.dart';

class WishListProvider extends ChangeNotifier {
  WishListProvider(this._wishListService);

  final WishListService _wishListService;

  bool _isLoading = false;
  bool _requiresAuth = false;
  String? _errorMessage;
  List<WishlistItemModel> _items = const [];

  bool get isLoading => _isLoading;
  bool get requiresAuth => _requiresAuth;
  String? get errorMessage => _errorMessage;
  List<WishlistItemModel> get items => _items;

  bool isWishlisted(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  Future<void> loadWishlist() async {
    _isLoading = true;
    _errorMessage = null;
    _requiresAuth = false;
    notifyListeners();

    final result = await _wishListService.fetchWishlist();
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

  Future<ActionFeedback> toggleWishlist(String productId) async {
    final existing = _items.where((i) => i.product.id == productId).toList();
    if (existing.isNotEmpty) {
      return removeItem(existing.first.id);
    }

    final result = await _wishListService.addToWishlist(productId);
    if (result.isUnauthorized) {
      _requiresAuth = true;
      notifyListeners();
      return const ActionFeedback(
        isSuccess: false,
        message: 'Please sign in to save items to your wishlist.',
        requiresAuth: true,
      );
    }
    if (result.isSuccess) {
      await loadWishlist();
      return const ActionFeedback(
        isSuccess: true,
        message: 'Added to wishlist!',
      );
    }
    return ActionFeedback(
      isSuccess: false,
      message: result.errorMessage ?? 'Already in wishlist or unable to add.',
    );
  }

  Future<ActionFeedback> removeItem(String wishlistItemId) async {
    final result = await _wishListService.removeFromWishlist(wishlistItemId);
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
      _items = _items.where((i) => i.id != wishlistItemId).toList();
      notifyListeners();
      return const ActionFeedback(
        isSuccess: true,
        message: 'Removed from wishlist.',
      );
    }
    return ActionFeedback(
      isSuccess: false,
      message: result.errorMessage ?? 'Could not remove from wishlist.',
    );
  }

  void clearLocalWishlist() {
    _items = const [];
    _requiresAuth = false;
    _errorMessage = null;
    notifyListeners();
  }
}
