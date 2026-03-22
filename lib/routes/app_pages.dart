import 'package:get/get.dart';

import '../modules/auth/Login/login_binding.dart';
import '../modules/auth/Login/login_view.dart';
import '../modules/auth/onboarding/onboarding_binding.dart';
import '../modules/auth/onboarding/onboarding_view.dart';
import '../modules/auth/signup_student/signup_student_binding.dart';
import '../modules/auth/signup_student/signup_student_view.dart';
import '../modules/auth/signup_teacher/signup_teacher_binding.dart';
import '../modules/auth/signup_teacher/signup_teacher_view.dart';
import '../modules/auth/walk_in/walk_in_binding.dart';
import '../modules/auth/walk_in/walk_in_view.dart';
import '../modules/main_shell/main_shell_binding.dart';
import '../modules/main_shell/main_shell_view.dart';
import '../modules/settings/settings_binding.dart';
import '../modules/settings/settings_view.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/splash/splash_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [

    /// SPLASH
    GetPage(
      name: AppRoutes.splash,
      page: () => SplashView(),
      binding: SplashBinding(),
    ),

    /// ONBOARDING
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),

    /// WALK IN
    GetPage(
      name: AppRoutes.walkIn,
      page: () => const WalkInView(),
      binding: WalkInBinding(),
    ),

    /// LOGIN
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),

    /// SIGNUP
    GetPage(
      name: AppRoutes.signupTeacher,
      page: () => const SignupTeacherView(),
      binding: SignupTeacherBinding(),
    ),
    GetPage(
      name: AppRoutes.signupStudent,
      page: () => const SignupStudentView(),
      binding: SignupStudentBinding(),
    ),

    /// MAIN SHELL — hosts UpdatesNavigator, CommunitiesNavigator, ChatsNavigator
    /// All screens inside those tabs are handled by their own Navigator.
    /// Do NOT register nested-navigator routes here.
    GetPage(
      name: AppRoutes.mainShell,
      page: () => const MainShellView(),
      binding: MainShellBinding(),
    ),

    /// SETTINGS — full-screen, outside nested navigators
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),

    // ── INTENTIONALLY REMOVED ────────────────────────────────────────────────
    // These were causing "controller required" build errors because AppPages
    // tried to construct the views without passing a controller.
    // They are now owned by their nested navigators:
    //
    // UpdatesNavigator   → updates, createNotice, reminders, reminderSent,
    //                       batchDetail (updates tab)
    // CommunitiesNavigator → communities, batchDetail
    // ChatsNavigator     → chats, chatDetail, contactInfo, imagePreview
    // ─────────────────────────────────────────────────────────────────────────
  ];
}