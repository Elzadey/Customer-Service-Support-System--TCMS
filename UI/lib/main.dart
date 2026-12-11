
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:voxtel/core/services/notification_service.dart';
import 'package:voxtel/firebase_options.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/features/account_type/account_type_screen.dart';
import 'package:voxtel/features/auth/login.dart';
import 'package:voxtel/features/auth/register.dart';
import 'package:voxtel/features/home/home_screen.dart';

import 'package:voxtel/features/onboarding/onboarding.dart';
import 'package:voxtel/features/splash/splash_screen.dart';
import 'package:voxtel/features/staff/staff_home_screen.dart';
import 'core/theme/app_theme.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  await NotificationService().initialize();
  runApp(const VoxtelApp());
}

class VoxtelApp extends StatelessWidget {
  const VoxtelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilPlusInit(
      designSize: const Size(393, 852),
      builder: (context, child) {
        return MaterialApp(
          title: 'VOXTEL',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: child,
          routes: {
            '/onboarding': (context) =>const OnboardingScreen(),
            '/account-type':(context) => const AccountTypeScreen(),
            '/login':(context) => const LoginScreen(),
            '/register':(context) => const RegisterScreen(),
            '/customer-home':(context) => const HomeScreen(),
            '/staff-home': (context) => const StaffHomeScreen(),
          },
        );
      },
      child: const SplashScreen(),
    );
  }
}
