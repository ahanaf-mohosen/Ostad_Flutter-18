import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/slide_model.dart';

class ServiceResult<T> {
  const ServiceResult({
    required this.isSuccess,
    this.data,
    this.errorMessage,
    this.isUnauthorized = false,
  });

  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final bool isUnauthorized;
}

class SlideService {
  SlideService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<SlideModel>>> fetchSlides() async {
    final response = await _networkCaller.getRequest(Urls.slides);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load slides',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final items = extractResultsList(response.responseData)
        .map(SlideModel.fromJson)
        .toList();
    return ServiceResult(isSuccess: true, data: items);
  }
}
