
class ApiConstants {
  ApiConstants._();

  // Base URL
  static const String baseUrl =
      'http://YOUR_BACKEND_IP:5094/api';

  // Authentication Endpoints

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
