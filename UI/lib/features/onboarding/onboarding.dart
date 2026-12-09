import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';

class OnboardingScreen extends StatefulWidget {
  static const String routeName = '/onboarding';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int currentIndex = 0;
  final PageController pageController = PageController();

  final List<Map<String, String>> pages = [
    {
      "image": "assets/onboarding/page_1.png",
      "title": "Better Communication\nStarts Here",
      "description": "Manage your telecom support experience \n through one simple platform",
    },

    {
      "image": "assets/onboarding/page_3.png",
      "title": "Stay Updated on\nYour Complaints.",
      "description": "Submit complaints and follow every update\nfrom submission to resolution.",
    },
    {
      "image": "assets/onboarding/page_2.png",
      "title": "Support Made Smarter.",
      "description":
          "Get helpful guidance and support through\nthe VOXTEL AI Assistant.",
    },
  ];

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(15.r),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/account-type');
                      },
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),
              // Page View
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index;
                    });
                  },
                  itemCount: pages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Background Container with Shadow
                              Container(
                                width: 340,
                                height: 280.h,
                                decoration: BoxDecoration(
                                  color: AppColors.lavender.withOpacity(.3),
                                  borderRadius: BorderRadius.circular(24.r),
                                  // boxShadow: [
                                  //   BoxShadow(
                                  //     color: AppColors.accent.withValues(
                                  //       alpha: 0.2,
                                  //     ),
                                  //     blurRadius: 15,
                                  //     spreadRadius: 1,
                                  //     offset: const Offset(0, 6),
                                  //   ),
                                  // ],
                                ),
                              ),

                              // Onboarding Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24.r),
                                child: Image.asset(
                                  pages[index]['image']!,
                                  height: 250.h,
                                  width: 330.w,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 32.h),
                          // Note
                          Text(
                            pages[index]['title']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 28.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 14.h),

                          Text(
                            textAlign: TextAlign.center,
                            pages[index]['description']!,
                            style: TextStyle(fontSize: 16.sp),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // Page Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (index) {
                  bool isSelected = currentIndex == index;

                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    width: isSelected ? 32.w : 8.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.r),
                      color: isSelected
                          ? const Color(0xFF75518F)
                          : Color(0xffBFC7D2),
                    ),
                  );
                }),
              ),

              SizedBox(height: 50.h),

              // Next Button
              SizedBox(
                width: 358,
                height: 48.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75518F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  onPressed: () {
                    if (currentIndex == pages.length - 1) {
                      Navigator.pushReplacementNamed(context, '/account-type');
                    } else {
                      pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    }
                  },
                  child: Text(
                    currentIndex == pages.length - 1 ? 'Start Now' : 'Next',
                    style: TextStyle(color: Colors.white, fontSize: 14.sp),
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
