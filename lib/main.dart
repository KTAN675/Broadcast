import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'constant/app_colors.dart';
import 'core/init/init.dart';
import 'modules/auth/auth_controller.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  /// Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// Dependency initialization
  await Init.initialize();

  /// Global controllers
  Get.put(AuthController(), permanent: true);

  runApp(const BroadcastApp());
}

class BroadcastApp extends StatelessWidget {
  const BroadcastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: "Broadcast",
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        brightness: Brightness.dark,
      ),
    );
  }
}