/// FixPro - Service Booking Platform
///
/// A Flutter app for connecting customers with skilled workers
/// Converted from React to Flutter with GetX state management
///
/// Features:
/// - Customer side: Browse services, book workers, track bookings
/// - Worker side: Manage requests, jobs, and earnings
/// - Settings: Notifications, Profile image upload
/// - Firebase: Authentication, Firestore database, Storage for images

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/auth/onboarding_screen.dart';
import 'controllers/auth_controller.dart';
import 'controllers/booking_controller.dart';
import 'controllers/worker_controller.dart';
import 'controllers/job_service_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize global controllers
  // These are available throughout the app lifecycle
  Get.put(AuthController());
  Get.put(BookingController());
  Get.put(WorkerController());
  Get.put(JobServiceController());

  runApp(const FixProApp());
}

class FixProApp extends StatelessWidget {
  const FixProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FixPro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const OnboardingScreen(),
    );
  }
}
