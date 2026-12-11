import 'package:flutter/material.dart';

// Backend categories -> names shown in the app.
const Map<String, String> _displayCategories = {
  'Internet': 'Internet Connection',
  'Network': 'Network Coverage',
  'Billing': 'Billing',
  'TechnicalSupport': 'Technical Support',
  'Other': 'Other',
};

String statusLabel(String status) {
  switch (status) {
    case 'InProgress':
      return 'In Progress';
    case 'Resolved':
      return 'Complete';
    case 'Pending':
    default:
      return 'Open';
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'InProgress':
      return const Color(0xFF8B62A6);
    case 'Resolved':
      return const Color(0xFF45A88B);
    case 'Pending':
    default:
      return const Color(0xFFD6A344);
  }
}

String formatDate(DateTime? value, {bool withTime = false}) {
  if (value == null) return '';

  final date = '${value.day}/${value.month}/${value.year}';

  if (!withTime) return date;

  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');

  return '$date $hour:$minute';
}

class StaffComplaint {
  final int id;
  final int customerId;
  final int? employeeId;
  final String category;
  final String title;
  final String description;

  // Pending | InProgress | Resolved
  final String status;
  final String? resolution;
  final DateTime? createdAt;

  const StaffComplaint({
    required this.id,
    required this.customerId,
    required this.employeeId,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
    required this.resolution,
    required this.createdAt,
  });

  factory StaffComplaint.fromJson(Map<String, dynamic> json) {
    final raw = (json['description'] as String?) ?? '';

    String title;
    String description;

    // The app sends "title\n\ndescription" (the backend has no title column).
    final separator = raw.indexOf('\n\n');

    if (separator > 0 && separator <= 150) {
      title = raw.substring(0, separator).trim();
      description = raw.substring(separator + 2).trim();
    } else {
      description = raw.trim();
      title = description.length > 60
          ? '${description.substring(0, 60)}...'
          : description;
    }

    final category = (json['category'] as String?) ?? '';

    return StaffComplaint(
      id: json['id'] as int,
      customerId: json['customerId'] as int,
      employeeId: json['employeeId'] as int?,
      category: _displayCategories[category] ?? category,
      title: title,
      description: description,
      status: (json['status'] as String?) ?? 'Pending',
      resolution: json['resolution'] as String?,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? ''),
    );
  }
}

class HistoryItem {
  final int id;
  final String status;
  final String? notes;
  final DateTime? updatedAt;

  const HistoryItem({
    required this.id,
    required this.status,
    required this.notes,
    required this.updatedAt,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] as int,
      status: (json['status'] as String?) ?? 'Pending',
      notes: json['notes'] as String?,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? ''),
    );
  }
}

// Turns a raw retrieval source such as
//   **Doc title** | **Doc title** > **5. FAQ** > **Some question?** | .\\local\\File_Name.pdf
// into a short readable label:  "5. FAQ  ›  Some question?".
String cleanSourceLabel(String raw) {
  final text = raw.replaceAll('**', '').replaceAll('`', '');

  final parts = text.split('|').map((part) => part.trim()).toList();

  final docTitle = parts.first;

  // The heading path is the middle part ("Doc > Section > Subsection").
  final pathPart = parts.length >= 2 ? parts[1] : parts.first;

  final headings = pathPart
      .split('>')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty && part != docTitle)
      .toList();

  if (headings.isNotEmpty) {
    return headings.join('  \u203A  ');
  }

  // No headings: fall back to the file name.
  final file = parts.last.split(RegExp(r'[\\/]')).last;

  return file
      .replaceAll(RegExp(r'\.[A-Za-z0-9]+$'), '')
      .replaceAll('_', ' ')
      .trim();
}

class RagSuggestion {
  final String suggestion;
  final List<String> sources;
  final bool isMock;

  const RagSuggestion({
    required this.suggestion,
    required this.sources,
    required this.isMock,
  });

  factory RagSuggestion.fromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'];

    return RagSuggestion(
      suggestion: (json['suggestion'] as String?) ?? '',
      // Readable labels, without duplicates, at most 4.
      sources: rawSources is List
          ? rawSources
              .map((item) => cleanSourceLabel(item.toString()))
              .where((label) => label.isNotEmpty)
              .toSet()
              .take(4)
              .toList()
          : <String>[],
      isMock: (json['isMock'] as bool?) ?? false,
    );
  }
}
