import 'package:flutter/material.dart';
import 'flutterAppColors.dart';
import 'Authentication Service.dart';
import 'HelpScreen.dart';
import 'PrivacyScreen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // 3. الحالة الداخلية (State) لإدارة الأزرار
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    // جلب السمة (Theme) لسهولة الوصول
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الإعدادات',
              style: textTheme.headlineLarge?.copyWith(fontSize: 26),
            ),
            Text(
              'إدارة تفضيلات التطبيق',
              style: textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.secondaryContainer,
                fontSize: 14,
              ),
            ),
          ],
        ),
        toolbarHeight: 80,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- 1. بطاقة التفضيلات ---
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التفضيلات',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('الإشعارات'),
                      secondary: Icon(
                        Icons.notifications_none,
                        color: Theme.of(context).primaryColor,
                      ),
                      value: _notificationsEnabled,
                      onChanged: (bool value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                        // طباعة في الكونسول للتأكد من أن الزر يعمل
                        print("Notifications toggled: $value");
                        // TODO: إضافة منطق تفعيل/إلغاء الإشعارات (مثل flutter_local_notifications)
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('الوضع الليلي'),
                      secondary: Icon(
                        Icons.dark_mode_outlined,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      value: _darkModeEnabled,
                      onChanged: (bool value) {
                        setState(() {
                          _darkModeEnabled = value;
                        });
                        // طباعة في الكونسول للتأكد من أن الزر يعمل
                        print("Dark Mode toggled: $value");
                        // TODO: إضافة منطق تغيير السمة (Theme) (مثل GetX أو Provider)
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- 2. بطاقة الحساب والأمان ---
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الحساب والأمان',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      leading: Icon(
                        Icons.security_outlined,
                        color: Colors.green.shade400,
                      ),
                      title: const Text('الخصوصية والأمان'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {
                        // 4. تفعيل الزر: الانتقال إلى شاشة الخصوصية
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacyScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.help_outline,
                        color: Colors.blue.shade400,
                      ),
                      title: const Text('المساعدة والدعم'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {
                        // 5. تفعيل الزر: الانتقال إلى شاشة المساعدة
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HelpScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- 3. زر تسجيل الخروج ---
            Card(
              color: AppColors.destructive.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red.shade400),
                title: Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  // 6. تفعيل الزر: استدعاء دالة تسجيل الخروج
                  // AuthWrapper سيستمع لهذا التغيير ويعيد المستخدم لشاشة الدخول
                  AuthService().signOut();
                },
              ),
            ),

            const Spacer(), // لدفع الإصدار إلى الأسفل
            Text(
              'الإصدار 1.0.0',
              style: textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
