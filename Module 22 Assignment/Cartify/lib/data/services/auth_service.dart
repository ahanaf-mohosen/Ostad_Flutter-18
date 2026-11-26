import 'package:cartify/app/urls.dart';
import 'package:cartify/core/network/network_caller.dart';
import 'package:cartify/core/network/response_helpers.dart';
import 'package:cartify/core/services/cache_service.dart';
import 'package:cartify/data/models/user_model.dart';
import 'package:cartify/data/services/slide_service.dart';

class AuthResult {
  const AuthResult({
    required this.isSuccess,
    this.token,
    this.user,
    this.message,
  });

  final bool isSuccess;
  final String? token;
  final UserModel? user;
  final String? message;
}

class AuthService {
  AuthService(this._networkCaller, {CacheService? cacheService})
      : _cacheService = cacheService ?? CacheService.instance;

  final NetworkCaller _networkCaller;
  final CacheService _cacheService;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _networkCaller.postRequest(
      Urls.login,
      body: {'email': email, 'password': password},
    );
    if (!response.isSuccess) {
      return AuthResult(
        isSuccess: false,
        message: response.errorMessage ?? 'Login failed',
      );
    }

    final data = extractDataObject(response.responseData) ?? response.responseData;
    final token = (data?['token'] ?? response.responseData?['token'])?.toString();
    final rawUser = data?['user'];
    UserModel? user;
    if (rawUser is Map<String, dynamic>) {
      user = UserModel.fromJson(rawUser);
      await _cacheService.saveUserMap(user.toJson());
    }
    if (token != null && token.isNotEmpty) {
      await _cacheService.saveAccessToken(token);
    }
    return AuthResult(
      isSuccess: true,
      token: token,
      user: user,
      message: response.responseData?['msg']?.toString() ?? 'Login successful',
    );
  }

  Future<AuthResult> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String city,
  }) async {
    final response = await _networkCaller.postRequest(
      Urls.signup,
      body: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'phone': phone,
        'city': city,
      },
    );
    if (!response.isSuccess) {
      return AuthResult(
        isSuccess: false,
        message: response.errorMessage ?? 'Sign up failed',
      );
    }
    return AuthResult(
      isSuccess: true,
      message: response.responseData?['msg']?.toString() ??
          'Account created. Please verify OTP sent to your email.',
    );
  }

  Future<AuthResult> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _networkCaller.postRequest(
      Urls.verifyOtp,
      body: {'email': email, 'otp': otp},
    );
    if (!response.isSuccess) {
      return AuthResult(
        isSuccess: false,
        message: response.errorMessage ?? 'OTP verification failed',
      );
    }
    final data = extractDataObject(response.responseData) ?? response.responseData;
    final token = (data?['token'] ?? response.responseData?['token'])?.toString();
    final rawUser = data?['user'];
    UserModel? user;
    if (rawUser is Map<String, dynamic>) {
      user = UserModel.fromJson(rawUser);
      await _cacheService.saveUserMap(user.toJson());
    }
    if (token != null && token.isNotEmpty) {
      await _cacheService.saveAccessToken(token);
    }
    return AuthResult(
      isSuccess: true,
      token: token,
      user: user,
      message: response.responseData?['msg']?.toString() ?? 'OTP verified!',
    );
  }

  Future<ServiceResult<void>> resendOtp(String email) async {
    final response = await _networkCaller.postRequest(
      Urls.resendOtp,
      body: {'email': email},
    );
    return ServiceResult(
      isSuccess: response.isSuccess,
      errorMessage: response.errorMessage,
      isUnauthorized: response.isUnauthorized,
    );
  }

  Future<ServiceResult<UserModel>> fetchProfile() async {
    final response = await _networkCaller.getRequest(Urls.profile);
    if (!response.isSuccess) {
      return ServiceResult(
        isSuccess: false,
        errorMessage: response.errorMessage ?? 'Could not load profile',
        isUnauthorized: response.isUnauthorized,
      );
    }
    final obj = extractDataObject(response.responseData);
    if (obj == null) {
      return const ServiceResult(isSuccess: false, errorMessage: 'Empty profile');
    }
    final user = UserModel.fromJson(obj);
    await _cacheService.saveUserMap(user.toJson());
    return ServiceResult(isSuccess: true, data: user);
  }
}
