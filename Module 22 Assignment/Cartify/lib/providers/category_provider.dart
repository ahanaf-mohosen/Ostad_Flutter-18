import 'package:cartify/data/models/category_model.dart';
import 'package:cartify/data/services/category_service.dart';
import 'package:flutter/foundation.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider(this._categoryService);

  final CategoryService _categoryService;

  bool _isLoading = false;
  String? _errorMessage;
  List<CategoryModel> _categories = const [];
  CategoryModel? _selectedCategoryDetail;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CategoryModel> get categories => _categories;
  CategoryModel? get selectedCategoryDetail => _selectedCategoryDetail;

  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _categoryService.fetchCategories();
    _isLoading = false;
    if (result.isSuccess && result.data != null) {
      _categories = result.data!;
    } else {
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  Future<void> loadCategoryDetails(String id) async {
    final result = await _categoryService.fetchCategoryDetails(id);
    if (result.isSuccess) {
      _selectedCategoryDetail = result.data;
      notifyListeners();
    }
  }
}
