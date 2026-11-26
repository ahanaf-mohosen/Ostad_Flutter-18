/// Promotional banner slide returned by `/api/slides`.
class SlideModel {
  const SlideModel({
    required this.id,
    required this.photoUrl,
    required this.description,
    this.productId,
    this.brandId,
    this.categoryId,
  });

  final String id;
  final String photoUrl;
  final String description;
  final String? productId;
  final String? brandId;
  final String? categoryId;

  factory SlideModel.fromJson(Map<String, dynamic> json) {
    return SlideModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      photoUrl: (json['photo_url'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      productId: json['product']?.toString(),
      brandId: json['brand']?.toString(),
      categoryId: json['category']?.toString(),
    );
  }
}
