import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  // Override from the command line when needed, e.g. a real phone:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5094/api
  static const String _overrideBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  // Base URL
  //  - Chrome / Windows / iOS simulator: localhost
  //  - Android emulator: 10.0.2.2 (the emulator's alias for the PC)
  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) return _overrideBaseUrl;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'https://customer-service-support-system-tcms-production.up.railway.app/api';
    }

    return 'https://customer-service-support-system-tcms-production.up.railway.app/api';
  }

  // Authentication Endpoints

  static const String customerRegister =
      '/auth/customer/register';

  static const String customerLogin =
      '/auth/customer/login';

  static const String employeeLogin =
      '/auth/employee/login';

  // Health Check

  static const String health =
      '/health';

  // Complaint Endpoints

  static const String createComplaint =
      '/complaints';

  static const String myComplaints =
      '/complaints/my';

  static const String allComplaints =
      '/complaints';

  // Complaint Details

  static String complaintDetails(int id) =>
      '/complaints/$id';

  // Update Complaint Status

  static String updateComplaintStatus(int id) =>
      '/complaints/$id/status';

  // Complaint History

  static String complaintHistory(int id) =>
      '/complaints/$id/history';

  // AI Suggestion

  static String complaintSuggestion(int id) =>
      '/complaints/$id/suggest';
}
