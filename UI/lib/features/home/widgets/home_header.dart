
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';

class HomeHeader extends StatefulWidget {
  final String userName;
  final int openCount;
  final int inProgressCount;
  final int completeCount;

  const HomeHeader({
    super.key,
    this.userName = 'User',
    required this.openCount,
    required this.inProgressCount,
    required this.completeCount,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  late Future<String> _userNameFuture;

  @override
  void initState() {
    super.initState();
    _userNameFuture = _getUserName();
  }

  // Get current user's full name from Firestore.
  Future<String> _getUserName() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return widget.userName;
    }

    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final fullName = document.data()?['fullName'] as String?;

      if (fullName != null && fullName.trim().isNotEmpty) {
        return fullName.trim();
      }

      return widget.userName;
    } catch (e) {
      debugPrint('Error getting username: $e');
      return widget.userName;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28.r),
          bottomRight: Radius.circular(28.r),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: FutureBuilder<String>(
                  future: _userNameFuture,
                  builder: (context, snapshot) {
                    final displayName = snapshot.data ?? 'User';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13.sp,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              CircleAvatar(
                radius: 21.r,
                backgroundColor: Colors.white24,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {},
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 23.sp,
                  ),
                ),
              ),

              SizedBox(width: 10.w),

              FutureBuilder<String>(
                future: _userNameFuture,
                builder: (context, snapshot) {
                  final name = snapshot.data ?? 'U';

                  return CircleAvatar(
                    radius: 20.r,
                    backgroundColor: AppColors.lavender,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          SizedBox(height: 24.h),

          Row(
            children: [
              _buildStat(
                'Open',
                widget.openCount,
                const Color(0xFFE6B65C),
              ),
              SizedBox(width: 8.w),
              _buildStat(
                'In Progress',
                widget.inProgressCount,
                const Color(0xFFB58ACB),
              ),
              SizedBox(width: 8.w),
              _buildStat(
                'Complete',
                widget.completeCount,
                const Color(0xFF55B69B),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String title, int count, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 7.w,
                  height: 7.w,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 5.w),
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 5.h),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 21.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
