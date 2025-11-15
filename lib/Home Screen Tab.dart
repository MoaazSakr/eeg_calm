import 'package:EEG_Calm/BreathingExerciseWidget.dart';
import 'package:EEG_Calm/flutterAppColors.dart';
import 'package:EEG_Calm/scanscreen.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'dart:math'; // 1. لم نعد بحاجة إليه
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // (البيانات الوهمية كما هي)
  final int _calmPercent = 85;
  final int _stressPercent = 23;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  void _requestPermissions() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  // 2. ❌ تم حذف دالة _addTestAlert(userId) ❌

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = context.watch<User?>();
    final String? userId = user?.uid;

    return Scaffold(
      appBar: AppBar(
        // (AppBar كما هو)
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مرحباً بك',
              style: textTheme.headlineLarge?.copyWith(fontSize: 26),
            ),
            Text(
              'مراقبة نشاطك الدماغي والحالة النفسية',
              style: textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.secondaryContainer,
                fontSize: 14,
              ),
            ),
          ],
        ),
        toolbarHeight: 80,
        actions: [
          IconButton(
            icon: Icon(Icons.bluetooth, color: AppColors.primaryBlue),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ScanScreen()),
              );
            },
            tooltip: 'البحث عن جهاز',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamBuilder<QuerySnapshot>(
              // (StreamBuilder كما هو)
              stream: userId == null
                  ? null
                  : _db
                      .collection('users')
                      .doc(userId)
                      .collection('alerts')
                      .orderBy('timestamp', descending: true)
                      .limit(10)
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
                final alerts = snapshot.data?.docs ?? [];
                final alertCount = alerts.length;

                return _buildDashboardUI(context, textTheme, alertCount, alerts);
              },
            ),
          ],
        ),
      ),
      // 3. ❌ تم حذف الزر العائم (FloatingActionButton) ❌
    );
  }

  // -------------------------------------------------------------------
  // ❗️❗️ الدوال المساعدة (Helper Widgets/Functions) التي طلبتها ❗️❗️
  // -------------------------------------------------------------------

  Widget _buildDashboardUI(
    BuildContext context,
    TextTheme textTheme,
    int alertCount,
    List<QueryDocumentSnapshot> alertDocs,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // (GridView كما هو)
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9, 
          children: [
            _buildSummaryCard(
              context,
              '${_calmPercent}%',
              'الهدوء',
              AppColors.primaryBlue,
              Icons.bubble_chart_outlined,
            ),
            _buildSummaryCard(
              context,
              '${_stressPercent}%',
              'التوتر',
              AppColors.primaryGreen,
              Icons.grass_outlined,
            ),
            _buildSummaryCard(
              context,
              alertCount.toString(),
              'تنبيهات',
              AppColors.primaryLavender,
              Icons.warning_amber_rounded,
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          'سجل التنبيهات',
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 16),
        if (alertDocs.isEmpty)
          const Center(
            child: Text(
              'لا توجد تنبيهات حتى الآن.',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: alertDocs.length,
            itemBuilder: (context, index) {
              final alert = alertDocs[index].data() as Map<String, dynamic>;
              // 4. ❗️ جلب ID المستند (Alert ID)
              final alertId = alertDocs[index].id; 
              
              return _buildAlertCard(
                context: context,
                alertId: alertId, // 5. ❗️ تمرير الـ ID
                title: alert['title'] ?? 'تنبيه غير معروف',
                description: alert['description'] ?? '',
                timestamp: alert['timestamp'],
                type: alert['type'] ?? 'info',
              );
            },
          ),
      ],
    );
  }

  Widget _buildAlertCard({
    required BuildContext context,
    required String alertId, // 6. ❗️ استقبال الـ ID
    required String title,
    required String description,
    required Timestamp? timestamp,
    required String type,
  }) {
    final Map<String, dynamic> style = _getAlertStyle(type);
    String timeAgo = 'الآن';
    if (timestamp != null) {
      timeAgo = _formatTimeAgo(timestamp.toDate());
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (type == 'critical') {
            // 7. ❗️ تمرير الـ ID إلى النافذة المنبثقة
            _showStressAlertModal(context, title, description, alertId);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            // (بقية تصميم البطاقة كما هو)
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: (style['color'] as Color).withOpacity(0.1),
                child: Icon(style['icon'], color: style['color'], size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      description,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeAgo,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // 8. ❗️ تعديل دالة النافذة المنبثقة الأولى
  void _showStressAlertModal(BuildContext context, String title, String description, String alertId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // (التصميم كما هو)
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(modalContext).pop(),
                ),
              ),
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.red.withOpacity(0.1),
                child: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 30),
              ),
              const SizedBox(height: 16),
              Text(
                'تنبيه: $title',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '$description. ننصح بأخذ استراحة وممارسة تمرين التنفس.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  Navigator.of(modalContext).pop();
                  // 9. ❗️ تمرير الـ ID إلى النافذة المنبثقة الثانية
                  _showBreathingExerciseModal(context, alertId);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('ابدأ تمرين التنفس'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // 10. ❗️ تعديل دالة النافذة المنبثقة الثانية
  void _showBreathingExerciseModal(BuildContext context, String alertId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        // 11. ❗️ تمرير الـ ID إلى ويدجت التمرين
        return BreathingExerciseWidget(alertId: alertId);
      },
    );
  }
  
  // -------------------------------------------------------------------
  // ❗️❗️ الدوال المساعدة التي طلبتها ❗️❗️
  // -------------------------------------------------------------------

  /// دالة لتحويل الوقت إلى "منذ كذا"
  String _formatTimeAgo(DateTime time) {
    final duration = DateTime.now().difference(time);
    if (duration.inDays > 0) {
      return 'منذ ${duration.inDays} أيام';
    } else if (duration.inHours > 0) {
      return 'منذ ${duration.inHours} ساعة';
    } else if (duration.inMinutes > 0) {
      return 'منذ ${duration.inMinutes} دقائق';
    } else {
      return 'الآن';
    }
  }

  /// ويدجت لبناء البطاقات العلوية (الهدوء، التوتر، التنبيهات)
  Widget _buildSummaryCard(
    BuildContext context,
    String value,
    String label,
    Color color,
    IconData icon,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        // (إصلاح الـ Overflow)
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// دالة لإرجاع الأيقونة واللون المناسب لنوع التنبيه
  Map<String, dynamic> _getAlertStyle(String type) {
    switch (type) {
      case 'critical':
        return {
          'icon': Icons.warning_amber_rounded,
          'color': Colors.red.shade400,
        };
      case 'success':
        return {
          'icon': Icons.check_circle_outline,
          'color': Colors.green.shade400,
        };
      case 'info':
      default:
        return {
          'icon': Icons.info_outline,
          'color': Colors.blue.shade400,
        };
    }
  }
}