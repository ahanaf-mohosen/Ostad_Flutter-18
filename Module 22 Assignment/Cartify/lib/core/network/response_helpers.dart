/// Shared JSON parsing helpers for standard API envelopes (`{data: {results: [...]}}` or `{data: [...]}`).
List<Map<String, dynamic>> extractResultsList(Map<String, dynamic>? payload) {
  if (payload == null) return const [];
  final data = payload['data'];
  if (data is Map<String, dynamic>) {
    final results = data['results'];
    if (results is List) {
      return results.whereType<Map<String, dynamic>>().toList();
    }
  }
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList();
  }
  return const [];
}

Map<String, dynamic>? extractDataObject(Map<String, dynamic>? payload) {
  if (payload == null) return null;
  final data = payload['data'];
  if (data is Map<String, dynamic>) return data;
  return null;
}
