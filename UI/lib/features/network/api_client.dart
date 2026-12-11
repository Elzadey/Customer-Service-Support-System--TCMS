import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_constants.dart';

// A readable error that screens can show directly in a SnackBar.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  factory ApiException.fromDio(DioException e) {
    final response = e.response;

    // No response at all: server down, wrong address, timeout, CORS...
    if (response == null) {
      return ApiException(
        'Cannot reach the server. Please check your connection.',
      );
    }

    final status = response.statusCode;
    final data = response.data;

    if (data is Map) {
      // { "message": "..." } returned by our controllers
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return ApiException(message, status);
      }

      // Validation errors: { "errors": { "Field": ["msg", ...] } }
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return ApiException(first.first.toString(), status);
        }
      }
    }

    switch (status) {
      case 401:
        return ApiException('Invalid credentials.', status);
      case 403:
        return ApiException(
          'You are not allowed to do this.',
          status,
        );
      case 404:
        return ApiException('Not found.', status);
      case 409:
        return ApiException('This already exists.', status);
      default:
        return ApiException(
          'Server error. Please try again.',
          status,
        );
    }
  }

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';
  static const String _roleKey = 'auth_role';
  static const String _nameKey = 'auth_name';
  static const String _idKey = 'auth_id';
  static const String _phoneKey = 'auth_phone';

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Attach the saved JWT to every request automatically.
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
      ),
    );

    return client;
  }

  // Session

  static Future<void> saveSession({
    required String token,
    required String role,
    required String fullName,
    required int id,
    String? phone,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _roleKey, value: role);
    await _storage.write(key: _nameKey, value: fullName);
    await _storage.write(key: _idKey, value: id.toString());

    if (phone != null) {
      await _storage.write(key: _phoneKey, value: phone);
    } else {
      await _storage.delete(key: _phoneKey);
    }
  }

  static Future<String?> getToken() =>
      _storage.read(key: _tokenKey);

  static Future<String?> getRole() =>
      _storage.read(key: _roleKey);

  static Future<String?> getFullName() =>
      _storage.read(key: _nameKey);

  static Future<String?> getPhone() =>
      _storage.read(key: _phoneKey);

  static Future<int?> getUserId() async {
    final value = await _storage.read(key: _idKey);
    return value == null ? null : int.tryParse(value);
  }

  static Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _idKey);
    await _storage.delete(key: _phoneKey);
  }
}
