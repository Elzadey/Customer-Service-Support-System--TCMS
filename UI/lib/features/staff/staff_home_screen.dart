import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/auth/data/auth_service_data.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/staff/models/staff_complaint.dart';
import 'package:voxtel/features/staff/services/staff_service.dart';
import 'package:voxtel/features/staff/staff_complaint_details_screen.dart';
import 'package:voxtel/features/staff/widgets/status_chip.dart';

class StaffHomeScreen extends StatefulWidget {
  static const String routeName = '/staff-home';

  const StaffHomeScreen({super.key});

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  final StaffService _service = StaffService();
  final AuthService _authService = AuthService();

  late Future<List<StaffComplaint>> _future;

  String _employeeName = '';

  // null = all, otherwise Pending | InProgress | Resolved
  String? _filter;

  @override
  void initState() {
    super.initState();
    _future = _service.getAllComplaints();
    _loadName();
  }

  Future<void> _loadName() async {
    final name = await ApiClient.getFullName();

    if (!mounted) return;

    setState(() => _employeeName = name ?? '');
  }

  Future<void> _reload() async {
    final next = _service.getAllComplaints();

    setState(() => _future = next);

    try {
      await next;
    } catch (_) {
      // The error is shown by the FutureBuilder.
    }
  }

  Future<void> _logout() async {
    await _authService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/account-type',
      (route) => false,
    );
  }

  Future<void> _open(StaffComplaint complaint) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            StaffComplaintDetailsScreen(complaint: complaint),
      ),
    );

    if (!mounted) return;

    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: 72.h,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Complaints',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 21.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_employeeName.isNotEmpty)
              Text(
                'Signed in as $_employeeName',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: FutureBuilder<List<StaffComplaint>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                        ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return _buildError(snapshot.error);
                }

                final all = snapshot.data ?? [];

                final complaints = _filter == null
                    ? all
                    : all.where((c) => c.status == _filter).toList();

                if (complaints.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(
                      children: [
                        SizedBox(height: 120.h),
                        Center(
                          child: Text(
                            'No complaints found.',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(18.w, 6.h, 18.w, 30.h),
                    itemCount: complaints.length,
                    itemBuilder: (context, index) {
                      return _buildCard(complaints[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = <MapEntry<String?, String>>[
      const MapEntry(null, 'All'),
      const MapEntry('Pending', 'Open'),
      const MapEntry('InProgress', 'In Progress'),
      const MapEntry('Resolved', 'Complete'),
    ];

    return SizedBox(
      height: 48.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        children: filters.map((entry) {
          final selected = _filter == entry.key;

          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: selected,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.primaryText,
                fontSize: 12.sp,
              ),
              onSelected: (_) {
                setState(() => _filter = entry.key);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCard(StaffComplaint complaint) {
    return InkWell(
      borderRadius: BorderRadius.circular(17.r),
      onTap: () => _open(complaint),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(15.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17.r),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${complaint.id}  ·  Customer ${complaint.customerId}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
                StatusChip(status: complaint.status),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              complaint.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              '${complaint.category} · ${formatDate(complaint.createdAt)}',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(Object? error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 45.sp,
            ),
            SizedBox(height: 12.h),
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: _reload,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
