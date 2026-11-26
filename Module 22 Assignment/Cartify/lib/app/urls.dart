/// Central REST API endpoints for the Cartify e-commerce backend.
abstract final class Urls {
  static const String baseUrl = 'https://ecom-rs8e.onrender.com/api';

  // Public catalog endpoints
  static const String slides = '$baseUrl/slides';
  static const String brands = '$baseUrl/brands';
  static String brandDetails(String id) => '$baseUrl/brands/$id';

  static const String categories = '$baseUrl/categories';
  static String categoryDetails(String id) => '$baseUrl/categories/$id';

  static String products({
    int count = 50,
    String? brandId,
    String? categoryId,
  }) {
    final params = <String, String>{'count': '$count'};
    if (brandId != null && brandId.isNotEmpty) {
      params['brand'] = brandId;
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      params['category'] = categoryId;
    }
    return Uri.parse('$baseUrl/products').replace(queryParameters: params).toString();
  }

  static String productDetails(String id) => '$baseUrl/products/id/$id';

  static String reviewsByProduct(String productId) =>
      Uri.parse('$baseUrl/reviews').replace(queryParameters: {'product': productId}).toString();

  static const String createReview = '$baseUrl/reviews';

  // Authentication endpoints
  static const String login = '$baseUrl/auth/login';
  static const String signup = '$baseUrl/auth/signup';
  static const String verifyOtp = '$baseUrl/auth/verify-otp';
  static const String resendOtp = '$baseUrl/auth/resend-otp';
  static const String profile = '$baseUrl/auth/profile';

  // Protected user endpoints (require `token` header)
  static const String cart = '$baseUrl/cart';
  static String deleteCartItem(String id) => '$baseUrl/cart/$id';

  static const String wishlist = '$baseUrl/wishlist';
  static String deleteWishlistItem(String id) => '$baseUrl/wishlist/$id';
}
