import 'package:cartify/data/models/review_model.dart';
import 'package:cartify/data/services/review_service.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:flutter/foundation.dart';

class ReviewProvider extends ChangeNotifier {
  ReviewProvider(this._reviewService);

  final ReviewService _reviewService;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  List<ReviewModel> _reviews = const [];

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<ReviewModel> get reviews => _reviews;

  Future<void> loadReviews(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _reviewService.fetchReviews(productId);
    _isLoading = false;
    if (result.isSuccess && result.data != null) {
      _reviews = result.data!;
    } else {
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  Future<ActionFeedback> submitReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    final result = await _reviewService.createReview(
      productId: productId,
      rating: rating,
      comment: comment,
    );
    _isSubmitting = false;
    notifyListeners();

    if (result.isUnauthorized) {
      return const ActionFeedback(
        isSuccess: false,
        message: 'Please sign in to submit a review.',
        requiresAuth: true,
      );
    }
    if (result.isSuccess) {
      await loadReviews(productId);
      return const ActionFeedback(
        isSuccess: true,
        message: 'Review submitted!',
      );
    }
    return ActionFeedback(
      isSuccess: false,
      message: result.errorMessage ?? 'Could not submit review.',
    );
  }
}
