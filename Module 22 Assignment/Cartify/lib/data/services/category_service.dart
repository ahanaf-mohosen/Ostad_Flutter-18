import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/category_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class CategoryService {
  CategoryService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<CategoryModel>>> fetchCategories() async {
    final response = await _networkCaller.getRequest(Urls.categories);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load categories',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final items = extractResultsList(response.responseData)
        .map(CategoryModel.fromJson)
        .toList();
    return ServiceResult(isSuccess: true, data: items);
  }

  Future<ServiceResult<CategoryModel>> fetchCategoryDetails(String categoryId) async {
    final response =
        await _networkCaller.getRequest(Urls.categoryDetails(categoryId));
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load category details',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final obj = extractDataObject(response.responseData);
    if (obj == null) {
      return const ServiceResult(isSuccess: false, errorMessage: 'Category not found');
    }
    return ServiceResult(isSuccess: true, data: CategoryModel.fromJson(obj));
  }
}
