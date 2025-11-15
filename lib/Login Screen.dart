import 'package:EEG_Calm/Authentication%20Service.dart';
import 'package:EEG_Calm/Signup%20Screen.dart';
import 'package:EEG_Calm/flutterAppColors.dart';
import 'package:flutter/material.dart';
// تم حذف 'navigation_container' لأن AuthWrapper سيتعامل مع الانتقال

// 2. تحويلها إلى StatefulWidget لإدارة الحالة (Loading, Text)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 3. إضافة متغيرات الحالة
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String _errorMessage = '';

  // 4. دالة لمعالجة تسجيل الدخول
  void _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'يرجى ملء جميع الحقول.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    String result = await _authService.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return; // التحقق من أن الويدجت ما زال موجوداً

    if (result != "Success") {
      setState(() {
        _errorMessage = result; // عرض رسالة الخطأ من الخدمة
        _isLoading = false;
      });
    }
    // إذا كان "Success"، فإن AuthWrapper سيقوم تلقائيًا بنقل المستخدم.
    // لا نحتاج لكتابة Navigator.push هنا.
    // إذا استمر التحميل، أوقفه
    else if (_isLoading) {
       setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        // ... (تصميم الخلفية كما هو) ...
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.gradientTop, AppColors.gradientBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ... (اللوجو والعناوين كما هي) ...
                  
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.bubble_chart_outlined, 
                      size: 60,
                      color: AppColors.primaryBlue.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('EEG Calm', style: textTheme.headlineLarge),
                  Text(
                    'مراقبة النشاط الدماغي والاسترخاء',
                    style: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 48),

                  // Card
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ... (عنوان "تسجيل الدخول") ...

                        // 5. ربط حقول الإدخال بالـ Controllers
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade400),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور',
                            prefixIcon: Icon(Icons.lock_outline, color: Colors.grey.shade400),
                          ),
                          obscureText: true,
                        ),
                        // ... (نسيت كلمة المرور) ...
                        
                        // 6. عرض رسالة الخطأ
                        if (_errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        const SizedBox(height: 16),
                        // 7. تحديث زر تسجيل الدخول
                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin, // تعطيل الزر أثناء التحميل
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            elevation: 0,
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _isLoading
                                  ? [Colors.grey, Colors.grey]
                                  : [AppColors.primaryPink, AppColors.primaryBlue],
                                begin: Alignment.centerRight,
                                end: Alignment.centerLeft,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              height: 50,
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text(
                                      'تسجيل الدخول',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'ليس لديك حساب؟ ',
                              style: textTheme.bodyMedium,
                            ),
                            GestureDetector(
                              onTap: () {
                                // التنقل إلى شاشة التسجيل
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => SignupScreen()),
                                );
                              },
                              child: Text(
                                'إنشاء حساب',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // ... (رابط إنشاء حساب) ...
                      ],
                    ),
                  ),
                  // ... (الحقوق) ...
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}