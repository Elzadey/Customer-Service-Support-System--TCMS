
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/account_type/widgets/account_type_card.dart';

class AccountTypeScreen extends StatefulWidget {
  static const String routeName = '/account-type';

  const AccountTypeScreen({super.key});

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  String selectedType = 'Customer';

  void continueToLogin() {
    Navigator.pushReplacementNamed(
      context,
      '/login',
      arguments: selectedType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 24.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Welcome to VOXTEL.',
                style: TextStyle(
                  fontSize: 23.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),

              SizedBox(height: 8.h),

              Text(
                'Choose how you want to access the platform.',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.secondaryText,
                ),
              ),

              const Spacer(flex: 2),

              // Account Type Options
              AccountTypeCard(
                title: 'Customer',
                description: 'Submit and track your telecom complaints.',
                icon: Icons.person_outline_rounded,
                isSelected: selectedType == 'Customer',
                onTap: () {
                  setState(() {
                    selectedType = 'Customer';
                  });
                },
              ),

              SizedBox(height: 16.h),

              AccountTypeCard(
                title: 'Staff',
                description: 'Manage complaints and support customers.',
                icon: Icons.support_agent_rounded,
                isSelected: selectedType == 'Staff',
                onTap: () {
                  setState(() {
                    selectedType = 'Staff';
                  });
                },
              ),

              const Spacer(flex: 3),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: continueToLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue as $selectedType',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18.sp,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
