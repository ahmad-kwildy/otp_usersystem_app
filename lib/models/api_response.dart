class ApiResponse<T> {
  final bool success;
  final String? message;
  final String? error;
  final T? data;

  ApiResponse({
    required this.success,
    this.message,
    this.error,
    this.data,
  });

  factory ApiResponse.success({String? message, T? data}) {
    return ApiResponse(
      success: true,
      message: message,
      data: data,
    );
  }

  factory ApiResponse.error({required String error}) {
    return ApiResponse(
      success: false,
      error: error,
    );
  }

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>)? fromJsonT) {
    final bool success = json['error'] == null;
    
    return ApiResponse(
      success: success,
      message: json['message'],
      error: json['error'],
      data: success && fromJsonT != null && json['data'] != null 
          ? fromJsonT(json['data']) 
          : null,
    );
  }
}
