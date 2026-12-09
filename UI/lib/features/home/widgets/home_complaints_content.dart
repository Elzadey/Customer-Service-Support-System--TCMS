
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/complaiment/complaiment_list.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';
import 'package:voxtel/features/home/widgets/complaiment_card.dart';
import 'package:voxtel/features/home/widgets/home_empty_state.dart';
import 'package:voxtel/features/home/widgets/home_header.dart';

class HomeComplaintsContent extends StatelessWidget {
  final Stream<List<ComplaintModel>> complaintsStream;
  final VoidCallback onViewAll;

  const HomeComplaintsContent({
    super.key,
    required this.complaintsStream,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ComplaintModel>>(
      stream: complaintsStream,
      builder: (context, snapshot) {
        // Error State.
        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error);
        }

        // Loading State.
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final complaints = snapshot.data ?? [];

        // Calculate Statistics.
        final openCount = complaints
            .where((c) => c.status == ComplaintStatus.open)
            .length;

        final inProgressCount = complaints
            .where((c) => c.status == ComplaintStatus.inProgress)
            .length;

        final completeCount = complaints
            .where((c) => c.status == ComplaintStatus.complete)
            .length;

        return Column(
          children: [
            HomeHeader(
              userName: 'User',
              openCount: openCount,
              inProgressCount: inProgressCount,
              completeCount: completeCount,
            ),

            Expanded(
              child: _buildComplaintsList(
                context,
                complaints,
              ),
            ),
          ],
        );
      },
    );
  }

  // Display Complaints List.
  Widget _buildComplaintsList(
    BuildContext context,
    List<ComplaintModel> complaints,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 90.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'My Complaints',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onViewAll,
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          if (complaints.isEmpty)
            const HomeEmptyState()
          else
            ...complaints.map(
              (complaint) => ComplaintCard(
                complaint: complaint,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ComplaintDetailsScreen(
                            complaint: complaint,
                          ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // Error State.
  Widget _buildErrorState(Object? error) {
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
              'Something went wrong while loading complaints.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '$error',
              textAlign: TextAlign.center,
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
}
