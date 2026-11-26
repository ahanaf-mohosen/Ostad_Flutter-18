import 'package:cartify/data/models/slide_model.dart';
import 'package:cartify/data/services/slide_service.dart';
import 'package:flutter/foundation.dart';

class SlideProvider extends ChangeNotifier {
  SlideProvider(this._slideService);

  final SlideService _slideService;

  bool _isLoading = false;
  String? _errorMessage;
  List<SlideModel> _slides = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<SlideModel> get slides => _slides;

  Future<void> loadSlides() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _slideService.fetchSlides();
    _isLoading = false;
    if (result.isSuccess && result.data != null) {
      _slides = result.data!;
    } else {
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }
}
