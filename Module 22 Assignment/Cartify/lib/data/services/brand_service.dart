import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/brand_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class BrandService {
  BrandService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<BrandModel>>> fetchBrands() async {
    final response = await _networkCaller.getRequest(Urls.brands);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load brands',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final items = extractResultsList(response.responseData)
        .map(BrandModel.fromJson)
        .toList();
    return ServiceResult(isSuccess: true, data: items);
  }

  Future<ServiceResult<BrandModel>> fetchBrandDetails(String brandId) async {
    final response = await _networkCaller.getRequest(Urls.brandDetails(brandId));
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load brand details',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final obj = extractDataObject(response.responseData);
    if (obj == null) {
      return const ServiceResult(isSuccess: false, errorMessage: 'Brand not found');
    }
    return ServiceResult(isSuccess: true, data: BrandModel.fromJson(obj));
  }
}
