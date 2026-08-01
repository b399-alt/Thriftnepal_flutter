import 'package:dio/dio.dart';

/// Extracts the `{ message: "..." }` body the backend sends on error
/// responses, falling back to a readable message for network-level failures.
String resolveDioErrorMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String) {
    return data['message'] as String;
  }

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Connection timed out. Please try again.';
    case DioExceptionType.connectionError:
      return 'Could not connect to the server. Check your network.';
    default:
      return e.message ?? 'Something went wrong. Please try again.';
  }
}
