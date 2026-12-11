import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/complaiment/complaiment_list.dart';
import 'package:voxtel/features/home/home_controller.dart';
import 'package:voxtel/features/home/widgets/home_complaints_content.dart';
import 'package:voxtel/features/home/widgets/nav_bottom.dart';
import 'package:voxtel/features/profile/profile_screen.dart';
import 'package:voxtel/features/rag/widgets/ai_assistant_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/customer-home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeController _controller = HomeController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final selectedIndex = _controller.selectedIndex;

        return Scaffold(
          backgroundColor: AppColors.background,

          body: SafeArea(
            bottom: false,
            child: _buildCurrentScreen(selectedIndex),
          ),

          floatingActionButton: selectedIndex == 0 || selectedIndex == 2
              ? FloatingActionButton.extended(
                  onPressed: () => _controller.onCreateComplaint(context),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    'New Complaint',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : null,

          bottomNavigationBar: HomeBottomNav(
            selectedIndex: selectedIndex,
            onTap: _controller.onNavigationTap,
          ),
        );
      },
    );
  }

  Widget _buildCurrentScreen(int selectedIndex) {
    switch (selectedIndex) {
      case 1:
        return const AiAssistantScreen();

      case 2:
        return const SizedBox.expand(child: ComplaintListScreen());
      case 3:
        return ProfileScreen();

      default:
        return HomeComplaintsContent(
          complaintsStream: _controller.complaintsStream,
          onViewAll: () => _controller.onNavigationTap(2),
        );
    }
  }
}
