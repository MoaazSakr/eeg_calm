import 'package:EEG_Calm/Auth%20Wrapper.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    // الانتظار لمدة 3 ثوانٍ (يمكنك تغيير المدة)
    await Future.delayed(const Duration(seconds: 3), () {});
    
    // التحقق من أن الويدجت ما زال موجوداً (لم يتم إغلاق التطبيق)
    if (mounted) {
      // الانتقال إلى "البوابة" (AuthWrapper) واستبدال هذه الشاشة
      // (pushReplacement) يعني أن المستخدم لا يمكنه الضغط "رجوع" للعودة إلى شاشة البداية
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AuthWrapper()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/EEG Calm.jpg'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}