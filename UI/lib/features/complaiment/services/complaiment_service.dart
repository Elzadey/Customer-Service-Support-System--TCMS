import 'dart:async';

import 'package:dio/dio.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/network/api_constants.dart';

// Talks to the ASP.NET backend (SQL Server) instead of Firebase.
//
// The app uses one shared instance, so ComplaintService() can be called
// from any screen and a new complaint refreshes every open list.
class ComplaintService {
  ComplaintService._internal();

  static final ComplaintService _instance =
      ComplaintService._internal();

  factory ComplaintService() => _instance;

  // How often open lists re-check the server for status changes.
  static const Duration _pollInterval = Duration(seconds: 15);

  final Set<Future<void> Function()> _refreshers = {};

  // Create a complaint for the logged-in customer.
  //
  // The backend has no separate "title" column yet, so the title is sent
  // as the first paragraph of the description and split out again when
  // the complaints are loaded.
  Future<void> addComplaint(ComplaintModel complaint) async {
    try {
      await ApiClient.dio.post(
        ApiConstants.createComplaint,
        data: {
          'category': _toBackendCategory(complaint.category),
          'description':
              '${complaint.title.trim()}\n\n${complaint.description.trim()}',
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }

    refresh();
  }

  // Complaints of the logged-in customer.
  // Loads right away, then re-checks every few seconds while listened to.
  Stream<List<ComplaintModel>> getMyComplaints() {
    Timer? timer;
    late final StreamController<List<ComplaintModel>> controller;

    Future<void> load() async {
      try {
        final items = await _fetchMyComplaints();

        if (controller.hasListener) controller.add(items);
      } catch (e) {
        if (controller.hasListener) controller.addError(e);
      }
    }

    controller = StreamController<List<ComplaintModel>>.broadcast(
      onListen: () {
        _refreshers.add(load);
        load();
        timer = Timer.periodic(_pollInterval, (_) => load());
      },
      onCancel: () {
        timer?.cancel();
        _refreshers.remove(load);
      },
    );

    return controller.stream;
  }

  // Ask every open list to reload now.
  void refresh() {
    for (final reload in List.of(_refreshers)) {
      reload();
    }
  }

  Future<List<ComplaintModel>> _fetchMyComplaints() async {
    try {
      final response =
          await ApiClient.dio.get(ApiConstants.myComplaints);

      final data = response.data as List<dynamic>;

      return data
          .map((item) => _fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  ComplaintModel _fromJson(Map<String, dynamic> json) {
    final raw = (json['description'] as String?) ?? '';

    String title;
    String description;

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

    final created =
        DateTime.tryParse((json['createdAt'] as String?) ?? '');

    return ComplaintModel(
      id: '${json['id']}',
      title: title,
      category: _toDisplayCategory((json['category'] as String?) ?? ''),
      description: description,
      date: created == null
          ? ''
          : '${created.day}/${created.month}/${created.year}',
      status: _parseStatus(json['status']),
    );
  }

  // The backend only accepts: Internet, Billing, Network,
  // TechnicalSupport, Other. The app shows friendlier names.
  static const Map<String, String> _toBackend = {
    'Internet Connection': 'Internet',
    'Network Coverage': 'Network',
    'Billing': 'Billing',
    'Call Issues': 'TechnicalSupport',
    'SIM Card': 'TechnicalSupport',
    'Other': 'Other',
  };

  static const Map<String, String> _toDisplay = {
    'Internet': 'Internet Connection',
    'Network': 'Network Coverage',
    'Billing': 'Billing',
    'TechnicalSupport': 'Technical Support',
    'Other': 'Other',
  };

  String _toBackendCategory(String category) =>
      _toBackend[category] ?? 'Other';

  String _toDisplayCategory(String category) =>
      _toDisplay[category] ?? category;

  ComplaintStatus _parseStatus(dynamic value) {
    switch (value) {
      case 'InProgress':
        return ComplaintStatus.inProgress;
      case 'Resolved':
        return ComplaintStatus.complete;
      case 'Pending':
      default:
        return ComplaintStatus.open;
    }
  }
}