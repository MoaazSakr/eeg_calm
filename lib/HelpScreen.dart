import 'package:flutter/material.dart';

// شاشة "المساعدة والدعم" مع محتوى حقيقي (نموذج)

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المساعدة والدعم'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الأسئلة الشائعة (FAQ)',
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // استخدام ExpansionTile للأسئلة
            
            _buildFaqTile(
              context,
              question: 'كيف أقوم بتوصيل جهاز EEG الخاص بي؟',
              answer: 
                '1. تأكد من أن البلوتوث مفعل على هاتفك وأن جهاز EEG مشحون وقيد التشغيل.\n'
                '2. اذهب إلى الشاشة الرئيسية واضغط على أيقونة البلوتوث (📡) في الشريط العلوي.\n'
                '3. انتظر حتى تظهر قائمة الأجهزة، ثم اضغط على اسم جهازك للاتصال.',
            ),

            _buildFaqTile(
              context,
              question: 'لماذا لا تظهر أي بيانات في شاشة التقارير؟',
              answer: 
                'يتم إنشاء التقارير بناءً على الجلسات التي يتم تسجيلها من جهاز EEG. بمجرد توصيل جهازك وبدء جلسة، سيقوم التطبيق بتحليل البيانات وحفظها، وستظهر تلقائياً في شاشة التقارير.',
            ),

            _buildFaqTile(
              context,
              question: 'هل بياناتي آمنة؟',
              answer: 
                'نعم. جميع بياناتك، بما في ذلك بيانات موجات الدماغ، يتم تشفيرها وتخزينها بأمان باستخدام خدمات Google Firebase. يمكنك قراءة المزيد في صفحة "الخصوصية والأمان".',
            ),
            
            const Divider(height: 32),
            
            // قسم "اتصل بنا"
            Text(
              'هل تحتاج إلى مزيد من المساعدة؟',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('تواصل معنا عبر البريد'),
              subtitle: const Text('support@eegcalm.com'),
              onTap: () {
                // TODO: إضافة دالة لفتح تطبيق الإيميل
              },
            ),

          ],
        ),
      ),
    );
  }

  // ويدجت مساعد لبناء الأسئلة
  Widget _buildFaqTile(BuildContext context, {required String question, required String answer}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        childrenPadding: const EdgeInsets.all(16),
        children: [
          Text(
            answer,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}