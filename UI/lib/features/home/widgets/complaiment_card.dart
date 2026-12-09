
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';

class ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback? onTap;

  const ComplaintCard({
    super.key,
    required this.complaint,
    this.onTap,
  });

  Color get statusColor {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return const Color(0xFFD6A344);
      case ComplaintStatus.inProgress:
        return const Color(0xFF8B62A6);
      case ComplaintStatus.complete:
        return const Color(0xFF45A88B);
    }
  }

  String get statusText {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.complete:
        return 'Complete';
    }
  }

  int get currentStep {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return 0;
      case ComplaintStatus.inProgress:
        return 1;
      case ComplaintStatus.complete:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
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
                  complaint.id,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            complaint.title,
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7.h),
          Text(
            '${complaint.category} · ${complaint.date}',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 10.sp,
            ),
          ),
          SizedBox(height: 17.h),
          _buildProgress(),
          SizedBox(height: 14.h),
          Divider(color: AppColors.divider, height: 1),
          SizedBox(height: 9.h),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View Details',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11.sp,
                    color: AppColors.primaryText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress() {
    const labels = ['Open', 'In Progress', 'Complete'];

    return Row(
      children: List.generate(3, (index) {
        final isDone = index <= currentStep;

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 19.w,
                    height: 19.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone ? statusColor : AppColors.background,
                      border: Border.all(
                        color: isDone
                            ? statusColor
                            : AppColors.divider,
                      ),
                    ),
                    child: isDone
                        ? Icon(
                            Icons.check,
                            size: 12.sp,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  if (index != 2)
                    Expanded(
                      child: Container(
                        height: 2.h,
                        color: index < currentStep
                            ? statusColor
                            : AppColors.divider,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 5.h),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  labels[index],
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: isDone
                        ? AppColors.primaryText
                        : AppColors.secondaryText,
                    fontWeight: isDone
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
