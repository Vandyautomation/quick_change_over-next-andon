class BaseResponse<T> {
  final int? statusCode;
  final dynamic message;
  final T? data;

  BaseResponse({
    this.message,
    this.data,
    this.statusCode,
  });
  @override
  String toString() {
    return 'BaseResponse(statusCode: $statusCode, message: $message, data: $data)';
  }
}
