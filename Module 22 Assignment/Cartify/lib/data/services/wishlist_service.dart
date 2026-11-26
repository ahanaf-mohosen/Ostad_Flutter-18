import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/wishlist_item_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class WishListService {
  WishListService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<WishlistItemModel>>> fetchWishlist() async {
    final response = await _networkCaller.getRequest(Urls.wishlist);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load wishlist',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final items = extractResultsList(response.responseData)
        .map(WishlistItemModel.fromJson)
        .toList();
    return ServiceResult(isSuccess: true, data: items);
  }

  Future<ServiceResult<void>> addToWishlist(String productId) async {
    final response = await _networkCaller.postRequest(
      Urls.wishlist,
      body: {'product': productId},
    );
    return ServiceResult(
      isSuccess: response.isSuccess,
      errorMessage: response.errorMessage,
      isUnauthorized: response.isUnauthorized,
    );
  }

  Future<ServiceResult<void>> removeFromWishlist(String wishlistItemId) async {
    final response = await _networkCaller
        .deleteRequest(Urls.deleteWishlistItem(wishlistItemId));
    return ServiceResult(
      isSuccess: response.isSuccess,
      errorMessage: response.errorMessage,
      isUnauthorized: response.isUnauthorized,
    );
  }
}
