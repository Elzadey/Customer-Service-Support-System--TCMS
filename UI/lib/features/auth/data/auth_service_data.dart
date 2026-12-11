import 'package:dio/dio.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/network/api_constants.dart';

class AuthService {
  // Customer Registration (the customer logs in afterwards)
  Future<void> registerCustomer({
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      await ApiClient.dio.post(
        ApiConstants.customerRegister,
        data: {
          'fullName': fullName.trim(),
          'phoneNumber': phoneNumber.trim(),
          'password': password,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // Login
  //  - Customer: identifier = phone number (+ password)
  //  - Employee: identifier = national ID (no password)
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
    required String expectedRole,
  }) async {
    final isCustomer = expectedRole == 'Customer';

    try {
      final response = await ApiClient.dio.post(
        isCustomer
            ? ApiConstants.customerLogin
            : ApiConstants.employeeLogin,
        data: isCustomer
            ? {
                'phoneNumber': identifier.trim(),
                'password': password,
              }
            : {
                'nationalId': identifier.trim(),
              },
      );

      final data = response.data as Map<String, dynamic>;

      final role = data['role'] as String;
      final fullName = data['fullName'] as String;
      final id = data['id'] as int;

      await ApiClient.saveSession(
        token: data['token'] as String,
        role: role,
        fullName: fullName,
        id: id,
        phone: isCustomer ? identifier.trim() : null,
      );

      return {
        'id': id,
        'fullName': fullName,
        'role': role,
      };
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // Logout
  Future<void> logout() async {
    await ApiClient.clearSession();
  }
}
