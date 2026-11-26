import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/cart_item_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class CartService {
  CartService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<CartItemModel>>> fetchCartItems() async {
    final response = await _networkCaller.getRequest(Urls.cart);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load cart',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final items = extractResultsList(response.responseData)
        .map(CartItemModel.fromJson)
        .toList();
    return ServiceResult(isSuccess: true, data: items);
  }

  Future<ServiceResult<void>> addToCart({
    required String productId,
    int quantity = 1,
    String? color,
    String? size,
  }) async {
    final body = <String, dynamic>{
      'product': productId,
      'quantity': quantity,
      if (color != null && color.isNotEmpty) 'color': color,
      if (size != null && size.isNotEmpty) 'size': size,
    };
    final response = await _networkCaller.postRequest(Urls.cart, body: body);
    return ServiceResult(
      isSuccess: response.isSuccess,
      errorMessage: response.errorMessage,
      isUnauthorized: response.isUnauthorized,
    );
  }

  Future<ServiceResult<void>> deleteCartItem(String cartItemId) async {
    final response =
        await _networkCaller.deleteRequest(Urls.deleteCartItem(cartItemId));
    return ServiceResult(
      isSuccess: response.isSuccess,
      errorMessage: response.errorMessage,
      isUnauthorized: response.isUnauthorized,
    );
  }
}
