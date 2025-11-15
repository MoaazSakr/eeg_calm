import 'package:flutter/material.dart';

// شاشة "الخصوصية والأمان" مع محتوى حقيقي (نموذج)

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الخصوصية والأمان'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سياسة الخصوصية لتطبيق EEG Calm',
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'آخر تحديث: 15 نوفمبر 2025',
              style: textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // قسم 1: جمع البيانات
            _buildPrivacySection(
              context,
              title: '1. جمع البيانات',
              content: 
                'نحن نأخذ خصوصيتك على محمل الجد. يقوم تطبيق EEG Calm بجمع البيانات التالية فقط:\n\n'
                '• **بيانات الحساب:** الاسم، البريد الإلكتروني (الذي تقدمه عند التسجيل).\n'
                '• **بيانات EEG:** بيانات موجات الدماغ الأولية (Raw) من جهازك المتصل. يتم تخزين هذه البيانات بشكل آمن ولا يتم مشاركتها.\n'
                '• **بيانات التحليل:** النتائج المحسوبة (مثل مستويات التوتر والهدوء) والتقارير الأسبوعية المرتبطة بحسابك.',
            ),
            
            // قسم 2: استخدام البيانات
            _buildPrivacySection(
              context,
              title: '2. كيف نستخدم بياناتك',
              content: 
                'نستخدم بياناتك لتقديم خدمات التطبيق الأساسية:\n\n'
                '• لتزويدك بتقارير وتحليلات حول حالتك النفسية.\n'
                '• لإرسال تنبيهات (إذا قمت بتفعيلها) عند اكتشاف مستويات توتر عالية.\n'
                '• لتحسين وتطوير خوارزميات التحليل الخاصة بنا.',
            ),

            // قسم 3: أمان البيانات
            _buildPrivacySection(
              context,
              title: '3. أمان البيانات',
              content: 
                'جميع بياناتك، بما في ذلك بيانات EEG، يتم تشفيرها أثناء النقل والتخزين. نحن نستخدم خدمات Firebase الآمنة لضمان حماية معلوماتك. لن نقوم بمشاركة بياناتك الشخصية أو الصحية مع أي طرف ثالث دون موافقتك الصريحة.',
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت مساعد لبناء أقسام الشاشة
  Widget _buildPrivacySection(BuildContext context, {required String title, required String content}) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: textTheme.bodyLarge?.copyWith(height: 1.5), // لسهولة القراءة
        ),
        const Divider(height: 32),
      ],
    );
  }
}