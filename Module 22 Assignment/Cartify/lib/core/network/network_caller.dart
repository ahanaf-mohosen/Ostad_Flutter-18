import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:cartify/core/network/network_response.dart';
import 'package:cartify/core/services/cache_service.dart';
import 'package:http/http.dart' as http;

/// Centralized HTTP client for the Cartify REST API.
///
/// Uses a 30-second timeout to tolerate Render free-tier cold starts and sends
/// the `token` header expected by the Ostad CraftyBay/Cartify API.
class NetworkCaller {
  NetworkCaller({
    http.Client? client,
    CacheService? cacheService,
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 30),
  })  : _client = client ?? http.Client(),
        _cacheService = cacheService ?? CacheService.instance;

  final http.Client _client;
  final CacheService _cacheService;
  VoidCallback? onUnauthorized;
  final Duration timeout;

  void setUnauthorizedHandler(VoidCallback handler) {
    onUnauthorized = handler;
  }

  Future<Map<String, String>> _buildHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = await _cacheService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      headers['token'] = token;
    }
    return headers;
  }

  Future<NetworkResponse> getRequest(String url) async {
    return _send(() async {
      final headers = await _buildHeaders();
      return _client
          .get(Uri.parse(url), headers: headers)
          .timeout(timeout);
    });
  }

  Future<NetworkResponse> postRequest(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    return _send(() async {
      final headers = await _buildHeaders();
      return _client
          .post(
            Uri.parse(url),
            headers: headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(timeout);
    });
  }

  Future<NetworkResponse> patchRequest(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    return _send(() async {
      final headers = await _buildHeaders();
      return _client
          .patch(
            Uri.parse(url),
            headers: headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(timeout);
    });
  }

  Future<NetworkResponse> deleteRequest(String url) async {
    return _send(() async {
      final headers = await _buildHeaders();
      return _client
          .delete(Uri.parse(url), headers: headers)
          .timeout(timeout);
    });
  }

  Future<NetworkResponse> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      final decoded = _tryDecodeJson(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return NetworkResponse(
          isSuccess: true,
          statusCode: response.statusCode,
          responseData: decoded,
        );
      }

      if (response.statusCode == 401) {
        onUnauthorized?.call();
      }

      final message = decoded?['msg']?.toString() ??
          decoded?['message']?.toString() ??
          'Request failed with status ${response.statusCode}';

      return NetworkResponse(
        isSuccess: false,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: message,
      );
    } on TimeoutException {
      return const NetworkResponse(
        isSuccess: false,
        statusCode: 408,
        errorMessage: 'Request timed out. The server may be waking up—please retry.',
      );
    } catch (e) {
      return NetworkResponse(
        isSuccess: false,
        statusCode: -1,
        errorMessage: 'Network error: $e',
      );
    }
  }

  Map<String, dynamic>? _tryDecodeJson(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) {
        return parsed;
      }
      return {'data': parsed};
    } catch (_) {
      return null;
    }
  }
}
