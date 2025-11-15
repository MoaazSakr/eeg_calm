import 'package:EEG_Calm/flutterAppTheme.dart';
import 'package:EEG_Calm/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. استيراد Firebase
import 'firebase_options.dart'; // Import Firebase options
import 'package:intl/date_symbol_data_local.dart'; // 2. ❗️ استيراد لتهيئة التواريخ

// 3. تعديل الدالة main لتكون async
Future<void> main() async {
  // 4. ضمان تهيئة Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 5. تهيئة Firebase قبل تشغيل التطبيق
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions
        .currentPlatform, // (إذا كنت تستخدم FlutterFire CLI)
  );

  // 6. ❗️❗️ هذا هو السطر الذي يحل المشكلة
  // تهيئة اللغة العربية لتهيئة التواريخ
  await initializeDateFormatting('ar', null);

  runApp(const EegCalmApp());
}

class EegCalmApp extends StatelessWidget {
  const EegCalmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EEG Calm App',
      theme: AppTheme.lightTheme,
      // darkTheme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,

      // 5. تغيير الشاشة الرئيسية إلى AuthWrapper
      // هو سيقرر أي شاشة يعرضها
      home: const SplashScreen(),
    );
  }
}
