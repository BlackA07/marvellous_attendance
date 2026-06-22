// lib/main.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:device_preview/device_preview.dart';
import 'firebase_options.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase ko automated options ke sath initialize karna
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ✅ FIX: Release mode mein DevicePreview ko completely bypass kar diya gaya hai
  if (kReleaseMode) {
    runApp(const MyApp());
  } else {
    runApp(
      DevicePreview(
        enabled: !kReleaseMode,
        builder: (context) => const MyApp(),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Marvellous Attendance',
      debugShowCheckedModeBanner: false,

      // ✅ FIX: Release mode ke mutabiq settings switch ho jayengi automatically
      useInheritedMediaQuery: !kReleaseMode,
      locale: kReleaseMode ? null : DevicePreview.locale(context),
      builder: kReleaseMode ? null : DevicePreview.appBuilder,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      getPages: AppRoutes.routes,
    );
  }
}
