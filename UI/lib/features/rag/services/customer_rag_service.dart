import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/rag/models/ai_suggestion_response.dart';

class CustomerRagService {
  CustomerRagService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: _ragBaseUrl,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 40),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  static const String _overrideRagUrl =
      String.fromEnvironment('RAG_BASE_URL');

  static String get _ragBaseUrl {
    if (_overrideRagUrl.isNotEmpty) return _overrideRagUrl;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'https://nurturing-perfection-production-c993d5a2.up.railway.app';
    }

    return 'https://nurturing-perfection-production-c993d5a2.up.railway.app';
  }

  static const String _customerSuggestEndpoint = '/rag/customer/suggest';

  Future<AiSuggestionResponse> getSuggestion({
    required String description,
    String category = 'Other',
    int complaintId = 0,
  }) async {
    try {
      final response = await _dio.post(
        _customerSuggestEndpoint,
        data: {
          'category': category.trim().isEmpty ? 'Other' : category.trim(),
          'description': description.trim(),
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        return AiSuggestionResponse.fromJson(payload);
      }

      if (data is String && data.trim().isNotEmpty) {
        return AiSuggestionResponse(
          hasSolution: true,
          suggestion: data.trim(),
        );
      }

      return AiSuggestionResponse.notFound();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return AiSuggestionResponse.notFound();
      }
      throw ApiException.fromDio(e);
    }
  }
}
