import 'package:EEG_Calm/flutterAppColors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart'; 
// import 'dart:math'; // 1. لم نعد بحاجة إليه
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:provider/provider.dart'; 

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 2. ❌ تم حذف دالة _addTestReportData(userId) ❌

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = context.watch<User?>();
    final String? userId = user?.uid; 

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'التقارير والإحصائيات',
              style: textTheme.headlineLarge?.copyWith(fontSize: 26),
            ),
            Text(
              'تحليل نشاطك الأسبوعي',
              style: textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.secondaryContainer,
                fontSize: 14,
              ),
            ),
          ],
        ),
        toolbarHeight: 80,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: userId == null 
          ? null
          : _db
            .collection('users')
            .doc(userId)
            .collection('daily_reports')
            .limit(7) 
            .snapshots(),
        builder: (context, snapshot) {
          if (userId == null) {
            return const Center(child: Text('يتم تحميل المستخدم...'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'لا توجد بيانات تقارير لعرضها.\n البيانات ستظهر هنا بعد استخدام جهاز EEG.',
                textAlign: TextAlign.center,
              ),
            );
          }

          // بناء الواجهة بالبيانات الحقيقية
          return _buildReportUI(context, snapshot.data!.docs);
        },
      ),
      // 3. ❌ تم حذف الزر العائم (FloatingActionButton) ❌
    );
  }

  // -------------------------------------------------------------------
  // ❗️❗️ الدوال المساعدة (Helper Widgets/Functions) ❗️❗️
  // -------------------------------------------------------------------

  /// ويدجت لبناء الواجهة الكاملة للتقارير
  Widget _buildReportUI(BuildContext context, List<QueryDocumentSnapshot> docs) {
    // 1. حساب المتوسطات
    double totalCalm = 0;
    double totalStress = 0;
    for (var doc in docs) {
      var data = doc.data() as Map<String, dynamic>;
      totalCalm += (data['calm_avg'] as double?) ?? 0.0;
      totalStress += (data['stress_avg'] as double?) ?? 0.0;
    }
    final double avgCalm = docs.isEmpty ? 0 : totalCalm / docs.length;
    final double avgStress = docs.isEmpty ? 0 : totalStress / docs.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // البطاقات العلوية
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1, // إعطاء البطاقات مساحة عمودية أكبر
            children: [
              _buildSummaryCard(
                context,
                'متوسط الهدوء',
                '${avgCalm.toStringAsFixed(1)}%', // 79.4%
                '+5% عن الأسبوع السابق', // (بيانات وهمية للتغيير)
                AppColors.primaryBlue,
                Icons.arrow_upward,
              ),
              _buildSummaryCard(
                context,
                'متوسط التوتر',
                '${avgStress.toStringAsFixed(1)}%', // 20.6%
                '-5% عن الأسبوع السابق', // (بيانات وهمية للتغيير)
                AppColors.primaryPink,
                Icons.arrow_downward,
              ),
            ],
          ),
          const SizedBox(height: 32),

          // الرسم البياني
          Text(
            'النشاط الأسبوعي',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
          ),
          const SizedBox(height: 24),
          _buildBarChart(context, docs), // بناء الرسم البياني
          const SizedBox(height: 16),
          // مفتاح الرسم البياني
           Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(AppColors.primaryPink, 'توتر'),
              const SizedBox(width: 24),
              _buildLegendItem(AppColors.primaryBlue, 'هدوء'),
            ],
          ),
          
          const SizedBox(height: 32),
          // بطاقة "رؤى وتوصيات"
          _buildInsightCard(context),
        ],
      ),
    );
  }

  /// ويدجت لبناء البطاقات العلوية (متوسط الهدوء/التوتر)
  Widget _buildSummaryCard(BuildContext context, String title, String value, String change, Color color, IconData icon) {
    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0), // تقليل الحشو
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.black87), // تصغير الخط
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), // تصغير الخط
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 4),
                Flexible( // إضافة Flexible لالتفاف النص
                  child: Text(
                    change,
                    style: TextStyle(fontSize: 11, color: color), // تصغير الخط
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  /// دالة لبناء الرسم البياني (Bar Chart)
  Widget _buildBarChart(BuildContext context, List<QueryDocumentSnapshot> docs) {
    
    // حساب أعلى قيمة للرسم البياني (لضبط المقياس)
    double maxY = 0;
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final double calm = (data['calm_avg'] as double?) ?? 0.0;
      final double stress = (data['stress_avg'] as double?) ?? 0.0;
      if (calm > maxY) maxY = calm;
      if (stress > maxY) maxY = stress;
    }
    maxY = (maxY * 1.2).ceilToDouble(); // إضافة 20% كهامش
    if (maxY < 100) maxY = 100; // ضمان أن الحد الأدنى هو 100

    List<BarChartGroupData> barGroups = [];
    
    // إعادة ترتيب البيانات لضمان الترتيب الصحيح
    List<Map<String, dynamic>> sortedDocs = docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    sortedDocs.sort((a, b) => (a['day_of_week'] as int).compareTo(b['day_of_week'] as int));

    for (var data in sortedDocs) {
      final day = (data['day_of_week'] as int); // 1=Sunday, 2=Monday...
      final double calm = (data['calm_avg'] as double?) ?? 0.0;
      final double stress = (data['stress_avg'] as double?) ?? 0.0;
      
      barGroups.add(
        BarChartGroupData(
          x: day,
          barRods: [
            BarChartRodData(
              toY: calm,
              color: AppColors.primaryBlue,
              width: 14,
              borderRadius: BorderRadius.zero,
            ),
            BarChartRodData(
              toY: stress,
              color: AppColors.primaryPink,
              width: 14,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          maxY: maxY, // استخدام القيمة القصوى المحسوبة
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 4,
                    child: Text(_getWeekDay(value.toInt()), style: const TextStyle(fontSize: 10)),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          barGroups: barGroups,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.blueGrey,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                String label = rodIndex == 0 ? 'هدوء' : 'توتر';
                return BarTooltipItem(
                  '$label: ${rod.toY.toStringAsFixed(0)}%',
                  const TextStyle(color: Colors.white),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// دالة لتحويل رقم اليوم إلى نص (للرسم البياني)
  String _getWeekDay(int day) {
    // البيانات من Firestore هي 1=الأحد, 2=الاثنين...
    switch (day) {
      case 1: return 'الأحد';
      case 2: return 'الاثنين';
      case 3: return 'الثلاثاء';
      case 4: return 'الأربعاء';
      case 5: return 'الخميس';
      case 6: return 'الجمعة';
      case 7: return 'السبت';
      default: return '';
    }
  }

  /// ويدجت لبناء مفتاح الرسم البياني (الألوان)
  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }

  /// ويدجت لبناء بطاقة "رؤى وتوصيات"
  Widget _buildInsightCard(BuildContext context) {
    return Card(
      color: AppColors.primaryGreen.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: Icon(Icons.lightbulb_outline, color: AppColors.primaryGreen),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رؤى وتوصيات',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    'أداؤك ممتاز هذا الأسبوع! حافظ على مستويات الهدوء.',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}