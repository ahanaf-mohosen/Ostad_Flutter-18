import 'package:cartify/core/services/cache_service.dart';
import 'package:cartify/data/models/user_model.dart';
import 'package:cartify/data/services/auth_service.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService, {CacheService? cacheService})
      : _cacheService = cacheService ?? CacheService.instance;

  final AuthService _authService;
  final CacheService _cacheService;

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;
  UserModel? _user;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;
  UserModel? get user => _user;

  Future<void> restoreSession() async {
    _isLoggedIn = await _cacheService.isLoggedIn();
    final cachedUser = await _cacheService.getUserMap();
    if (cachedUser != null) {
      _user = UserModel.fromJson(cachedUser);
    }
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(email: email, password: password);
    _isLoading = false;
    if (result.isSuccess) {
      _isLoggedIn = true;
      _user = result.user;
      if (_user == null) {
        final profile = await _authService.fetchProfile();
        if (profile.isSuccess) {
          _user = profile.data;
        }
      }
      notifyListeners();
      return true;
    }

    _errorMessage = result.message ?? 'Invalid email or password';
    notifyListeners();
    return false;
  }

  Future<bool> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String city,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.signup(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      phone: phone,
      city: city,
    );
    _isLoading = false;
    if (!result.isSuccess) {
      _errorMessage = result.message ?? 'Unable to create account';
    }
    notifyListeners();
    return result.isSuccess;
  }

  Future<bool> verifyOtp({
    required String email,
    required String otp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.verifyOtp(email: email, otp: otp);
    _isLoading = false;
    if (result.isSuccess) {
      if (result.token != null && result.token!.isNotEmpty) {
        _isLoggedIn = true;
      }
      _user = result.user ?? _user;
      notifyListeners();
      return true;
    }
    _errorMessage = result.message ?? 'Invalid OTP code';
    notifyListeners();
    return false;
  }

  Future<bool> resendOtp(String email) async {
    final result = await _authService.resendOtp(email);
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
    }
    return result.isSuccess;
  }

  Future<void> refreshProfile() async {
    final result = await _authService.fetchProfile();
    if (result.isSuccess && result.data != null) {
      _user = result.data;
      _isLoggedIn = true;
      notifyListeners();
    } else if (result.isUnauthorized) {
      await handleUnauthorized();
    }
  }

  Future<void> handleUnauthorized() async {
    await _cacheService.clearAccessToken();
    _isLoggedIn = false;
    _user = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _cacheService.clearAccessToken();
    _isLoggedIn = false;
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }
}
