/// Customer review returned by `/api/reviews`.
class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    this.productId,
    this.avatarUrl,
    this.createdAt,
  });

  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String? productId;
  final String? avatarUrl;
  final DateTime? createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    String author = 'Customer';
    String? avatar;
    if (user is Map<String, dynamic>) {
      final first = (user['first_name'] ?? '').toString().trim();
      final last = (user['last_name'] ?? '').toString().trim();
      final full = '$first $last'.trim();
      if (full.isNotEmpty) {
        author = full;
      }
      avatar = user['avatar_url']?.toString();
    }

    String? prodId;
    final product = json['product'];
    if (product is Map<String, dynamic>) {
      prodId = (product['_id'] ?? product['id'])?.toString();
    } else if (product != null) {
      prodId = product.toString();
    }

    final rawRating = json['rating'];
    final parsedRating = rawRating is num
        ? rawRating.toDouble()
        : double.tryParse('${rawRating ?? 5}') ?? 5.0;

    return ReviewModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      authorName: author,
      rating: parsedRating,
      comment: (json['comment'] ?? '').toString(),
      productId: prodId,
      avatarUrl: avatar,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
    );
  }
}
