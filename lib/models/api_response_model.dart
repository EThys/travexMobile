/// Enveloppe JSON Movago (`ApiResponseModel`).
class ApiResponseModel<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;
  final dynamic errors;

  const ApiResponseModel({
    required this.success,
    required this.message,
    this.data,
    this.meta,
    this.errors,
  });

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic raw)? parseData,
  }) {
    final raw = json['data'];
    return ApiResponseModel<T>(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: raw == null || parseData == null ? raw as T? : parseData(raw),
      meta: json['meta'] is Map<String, dynamic>
          ? json['meta'] as Map<String, dynamic>
          : null,
      errors: json['errors'],
    );
  }

  bool get hasError => !success;
}
