import 'package:cartify/data/models/brand_model.dart';
import 'package:cartify/data/services/brand_service.dart';
import 'package:flutter/foundation.dart';

class BrandProvider extends ChangeNotifier {
  BrandProvider(this._brandService);

  final BrandService _brandService;

  bool _isLoading = false;
  String? _errorMessage;
  List<BrandModel> _brands = const [];
  BrandModel? _selectedBrandDetail;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BrandModel> get brands => _brands;
  BrandModel? get selectedBrandDetail => _selectedBrandDetail;

  Future<void> loadBrands() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _brandService.fetchBrands();
    _isLoading = false;
    if (result.isSuccess && result.data != null) {
      _brands = result.data!;
    } else {
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  Future<void> loadBrandDetails(String id) async {
    final result = await _brandService.fetchBrandDetails(id);
    if (result.isSuccess) {
      _selectedBrandDetail = result.data;
      notifyListeners();
    }
  }
}
