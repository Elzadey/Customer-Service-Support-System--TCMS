class AiSuggestionResponse {
  final bool hasSolution;
  final String suggestion;
  final String? suggestedCategory;
  final List<String> sources;

  const AiSuggestionResponse({
    required this.hasSolution,
    required this.suggestion,
    this.suggestedCategory,
    this.sources = const [],
  });

  factory AiSuggestionResponse.fromJson(Map<String, dynamic> json) {
    final rawText = (json['suggestion'] ??
            json['answer'] ??
            json['response'] ??
            json['message'] ??
            '')
        .toString()
        .trim();

    final explicitFlag = json['hasSolution'] ??
        json['has_solution'] ??
        json['found'] ??
        json['isResolved'] ??
        json['is_resolved'];

    final resolvedFlag =
        explicitFlag is bool ? explicitFlag : rawText.isNotEmpty;

    final rawSources = json['sources'] ?? json['references'];
    final parsedSources = rawSources is List
        ? rawSources
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    final category = (json['suggestedCategory'] ??
            json['suggested_category'] ??
            json['category'])
        ?.toString()
        .trim();

    return AiSuggestionResponse(
      hasSolution: resolvedFlag && rawText.isNotEmpty,
      suggestion: rawText,
      suggestedCategory:
          (category == null || category.isEmpty) ? null : category,
      sources: parsedSources,
    );
  }

  factory AiSuggestionResponse.notFound() {
    return const AiSuggestionResponse(
      hasSolution: false,
      suggestion: '',
    );
  }
}
