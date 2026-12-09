
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';

class HomeBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const List<IconData> icons = [
    Icons.home_rounded,
    Icons.smart_toy_outlined,
    Icons.assignment_outlined,
    Icons.person_outline_rounded,
  ];

  static const List<String> labels = [
    'Home',
    'AI Assistant',
    'Complaint',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 9.h,
        bottom: 8.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.divider,
          ),
        ),
      ),
      child: Row(
        children: List.generate(4, (index) {
          final selected = selectedIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: 19.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.lavender
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      icons[index],
                      size: 21.sp,
                      color: selected
                          ? AppColors.primary
                          : AppColors.secondaryText,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: 9.sp,
                      color: selected
                          ? AppColors.primary
                          : AppColors.secondaryText,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
