import 'Authentication Service.dart';
import 'Navigation Container.dart';
import 'Login Screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 1. استيراد Provider

// هذا الويدجت هو "البوابة"

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // نستخدم StreamBuilder للاستماع إلى التغييرات في حالة المصادقة
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // 1. حالة التحميل (التحقق من المستخدم)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. إذا كان المستخدم مسجلاً دخوله
        if (snapshot.hasData && snapshot.data != null) {
          // اذهب إلى الشاشة الرئيسية (حاوية التنقل)
          // 2. نقوم بتوفير (Provide) بيانات المستخدم لجميع الشاشات الموجودة بداخلها
          return Provider<User?>.value(
            value: snapshot.data,
            child: const NavigationContainer(),
          );
        }

        // 3. إذا لم يكن المستخدم مسجلاً دخوله
        // اذهب إلى شاشة تسجيل الدخول
        return const LoginScreen();
      },
    );
  }
}