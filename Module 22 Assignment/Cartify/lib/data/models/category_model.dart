/// Product category returned by `/api/categories` and embedded on products.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.icon,
    this.parent,
  });

  final String id;
  final String title;
  final String slug;
  final String description;
  final String icon;
  final String? parent;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      icon: (json['icon'] ?? '').toString(),
      parent: json['parent']?.toString(),
    );
  }
}
