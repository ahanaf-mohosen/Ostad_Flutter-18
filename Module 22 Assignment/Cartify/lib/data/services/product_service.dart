import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/product_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class ProductService {
  ProductService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<ProductModel>>> fetchProducts({
    int count = 50,
    String? brandId,
    String? categoryId,
  }) async {
    final url = Urls.products(
      count: count,
      brandId: brandId,
      categoryId: categoryId,
    );
    final response = await _networkCaller.getRequest(url);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load products',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final items = extractResultsList(response.responseData)
        .map(ProductModel.fromJson)
        .toList();
    return ServiceResult(isSuccess: true, data: items);
  }

  Future<ServiceResult<ProductModel>> fetchProductDetails(String productId) async {
    final response =
        await _networkCaller.getRequest(Urls.productDetails(productId));
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load product details',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final obj = extractDataObject(response.responseData);
    if (obj == null) {
      return const ServiceResult(isSuccess: false, errorMessage: 'Product not found');
    }
    return ServiceResult(isSuccess: true, data: ProductModel.fromJson(obj));
  }
}
