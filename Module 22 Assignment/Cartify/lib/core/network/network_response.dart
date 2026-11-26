/// Normalized response wrapper returned by [NetworkCaller].
class NetworkResponse {
  const NetworkResponse({
    required this.isSuccess,
    required this.statusCode,
    this.responseData,
    this.errorMessage,
  });

  final bool isSuccess;
  final int statusCode;
  final Map<String, dynamic>? responseData;
  final String? errorMessage;

  bool get isUnauthorized => statusCode == 401;
}
