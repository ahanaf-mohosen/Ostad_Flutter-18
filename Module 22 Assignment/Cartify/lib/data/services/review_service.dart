import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/data/models/review_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class ReviewService {
  ReviewService(this._networkCaller);

  final NetworkCaller _networkCaller;

  Future<ServiceResult<List<ReviewModel>>> fetchReviews(String productId) async {
    final response =
        await _networkCaller.getRequest(Urls.reviewsByProduct(productId));
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Failed to load reviews',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final all = extractResultsList(response.responseData)
        .map(ReviewModel.fromJson)
        .toList();
    final filtered = all.where((r) => r.productId == productId).toList();
    return ServiceResult(
      isSuccess: true,
      data: filtered.isNotEmpty ? filtered : all,
    );
  }

  Future<ServiceResult<void>> createReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    final response = await _networkCaller.postRequest(
      Urls.createReview,
      body: {
        'product': productId,
        'rating': rating,
        'comment': comment,
      },
    );
    return ServiceResult(
      isSuccess: response.isSuccess,
      errorMessage: response.errorMessage,
      isUnauthorized: response.isUnauthorized,
    );
  }
}
