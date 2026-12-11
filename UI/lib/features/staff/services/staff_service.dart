import 'package:dio/dio.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/network/api_constants.dart';
import 'package:voxtel/features/staff/models/staff_complaint.dart';

// Employee calls to the ASP.NET backend.
class StaffService {
  Future<List<StaffComplaint>> getAllComplaints() async {
    try {
      final response =
          await ApiClient.dio.get(ApiConstants.allComplaints);

      final data = response.data as List<dynamic>;

      return data
          .map((item) =>
              StaffComplaint.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<StaffComplaint> getComplaint(int id) async {
    try {
      final response =
          await ApiClient.dio.get(ApiConstants.complaintDetails(id));

      return StaffComplaint.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<HistoryItem>> getHistory(int id) async {
    try {
      final response =
          await ApiClient.dio.get(ApiConstants.complaintHistory(id));

      final data = response.data as List<dynamic>;

      return data
          .map((item) =>
              HistoryItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // status: InProgress or Resolved (a resolution is required for Resolved)
  Future<void> updateStatus(
    int id,
    String status, {
    String? resolution,
    String? notes,
  }) async {
    try {
      await ApiClient.dio.patch(
        ApiConstants.updateComplaintStatus(id),
        data: {
          'status': status,
          'resolution': resolution,
          'notes': notes,
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // AI suggestion from the RAG service (can take a while).
  Future<RagSuggestion> getSuggestion(int id) async {
    try {
      final response = await ApiClient.dio.post(
        ApiConstants.complaintSuggestion(id),
        options: Options(
          receiveTimeout: const Duration(seconds: 75),
        ),
      );

      return RagSuggestion.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
