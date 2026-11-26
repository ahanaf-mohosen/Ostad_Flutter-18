import 'package:cartify/data/models/product_model.dart';
import 'package:cartify/data/services/product_service.dart';
import 'package:flutter/foundation.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._productService);

  final ProductService _productService;

  bool _isLoading = false;
  bool _isLoadingFiltered = false;
  bool _isLoadingDetails = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<ProductModel> _products = const [];
  List<ProductModel> _filteredProducts = const [];
  ProductModel? _selectedProduct;

  bool get isLoading => _isLoading;
  bool get isLoadingFiltered => _isLoadingFiltered;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<ProductModel> get products {
    if (_searchQuery.isEmpty) return _products;
    final query = _searchQuery.toLowerCase();
    return _products.where((p) {
      final brandMatch = p.brand?.title.toLowerCase().contains(query) ?? false;
      final catMatch = p.categories.any(
        (c) => c.title.toLowerCase().contains(query),
      );
      return p.title.toLowerCase().contains(query) || brandMatch || catMatch;
    }).toList();
  }

  List<ProductModel> get allProducts => _products;
  List<ProductModel> get filteredProducts => _filteredProducts;
  ProductModel? get selectedProduct => _selectedProduct;

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _productService.fetchProducts(count: 50);
    _isLoading = false;
    if (result.isSuccess && result.data != null) {
      _products = result.data!;
    } else {
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  Future<void> loadProductsByFilter({
    String? brandId,
    String? categoryId,
  }) async {
    _isLoadingFiltered = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _productService.fetchProducts(
      count: 50,
      brandId: brandId,
      categoryId: categoryId,
    );
    _isLoadingFiltered = false;
    if (result.isSuccess && result.data != null) {
      _filteredProducts = result.data!;
    } else {
      _filteredProducts = const [];
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  Future<void> loadProductDetails(String productId, {ProductModel? fallback}) async {
    _selectedProduct = fallback;
    _isLoadingDetails = true;
    notifyListeners();

    final result = await _productService.fetchProductDetails(productId);
    _isLoadingDetails = false;
    if (result.isSuccess && result.data != null) {
      _selectedProduct = result.data!;
    }
    notifyListeners();
  }
}
