import 'package:EEG_Calm/flutterAppColors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:intl/intl.dart' as intl;
// import 'dart:math'; // 1. لم نعد بحاجة إليه
import 'package:provider/provider.dart'; 

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 2. ❌ تم حذف دالة _addTestAchievement(userId) ❌


  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    final String? userId = user?.uid; 

    if (userId == null) {
      return const Center(child: Text('خطأ: لم يتم العثور على مستخدم.'));
    }
    
    final Future<DocumentSnapshot> userData = _db
        .collection('users')
        .doc(userId)
        .get();

    return SafeArea(
      child: Scaffold( 
        body: FutureBuilder<DocumentSnapshot>(
          future: userData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('حدث خطأ: ${snapshot.error}'));
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text('لم يتم العثور على بيانات المستخدم.'));
            }
      
            Map<String, dynamic> data = snapshot.data!.data() as Map<String, dynamic>;
            String name = data['name'] ?? 'مستخدم جديد';
            String email = data['email'] ?? 'لا يوجد إيميل';
            Timestamp? joinTimestamp = data['joinDate'];
            String joinDate = 'غير معروف';
            if (joinTimestamp != null) {
              joinDate = intl.DateFormat('d MMMM yyyy', 'ar')
                  .format(joinTimestamp.toDate());
            }
      
            String membershipDuration = 'مستخدم جديد';
            if (joinTimestamp != null) {
              final duration = DateTime.now().difference(joinTimestamp.toDate());
              if(duration.inDays > 90) {
                membershipDuration = 'مستخدم منذ ${duration.inDays ~/ 30} أشهر';
              } else if (duration.inDays > 1) { 
                  membershipDuration = 'مستخدم منذ ${duration.inDays} أيام';
              } else {
                membershipDuration = 'مستخدم جديد';
              }
            }
            
            return SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileHeader(
                    context,
                    name: name,
                    duration: membershipDuration,
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildPersonalInfoCard(
                          context,
                          name: name,
                          email: email,
                          joinDate: joinDate,
                        ),
                        const SizedBox(height: 24),
                        _buildAchievementsCard(context, userId), 
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        // 3. ❌ تم حذف الزر العائم (FloatingActionButton) ❌
      ),
    );
  }

  // -------------------------------------------------------------------
  // ❗️❗️ الدوال المساعدة (Helper Widgets/Functions) التي طلبتها ❗️❗️
  // -------------------------------------------------------------------

  /// ويدجت لبناء الهيدر (الجزء العلوي) للملف الشخصي
  Widget _buildProfileHeader(BuildContext context, {required String name, required String duration}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 32), // إضافة padding
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue.withOpacity(0.8), AppColors.primaryLavender.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Center( // إضافة Center
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 50, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Text(
              name, 
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            Text(
              duration, 
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ويدجت لبناء بطاقة المعلومات الشخصية
  Widget _buildPersonalInfoCard(BuildContext context, {required String name, required String email, required String joinDate}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المعلومات الشخصية',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            _buildInfoTile(
              context,
              label: 'الاسم',
              value: name, 
              icon: Icons.person,
              color: Colors.blue,
            ),
            const Divider(),
            _buildInfoTile(
              context,
              label: 'البريد الإلكتروني',
              value: email, 
              icon: Icons.email,
              color: Colors.purple,
            ),
            const Divider(),
            _buildInfoTile(
              context,
              label: 'تاريخ الانضمام',
              value: joinDate, 
              icon: Icons.calendar_today,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
  
  /// ويدجت مساعد لبناء سطر المعلومات (أيقونة + عنوان + قيمة)
  Widget _buildInfoTile(BuildContext context, {required String label, required String value, required IconData icon, required Color color}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(
        value,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  /// ويدجت لبناء بطاقة الإنجازات
  Widget _buildAchievementsCard(BuildContext context, String? userId) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الإنجازات',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // استخدام StreamBuilder لجلب الإنجازات من Firebase
            StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('users')
                  .doc(userId) // استخدام الـ ID
                  .collection('achievements')
                  .limit(4) // جلب آخر 4 إنجازات
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('لا توجد إنجازات حتى الآن.'),
                  );
                }

                // بناء GridView من البيانات الحقيقية
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.8,
                  ),
                  itemCount: snapshot.data!.docs.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    var data = doc.data() as Map<String, dynamic>;
                    
                    return _buildAchievementItem(
                      context,
                      data['title'] ?? 'إنجاز',
                      _getIconData(data['icon']),
                      _getColor(data['color']),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ويدجت مساعد لبناء بطاقة إنجاز واحدة
  Widget _buildAchievementItem(BuildContext context, String title, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(8.0), 
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 4.0), 
            Flexible( 
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11.0, 
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// دالة لتحويل اسم الأيقونة (String) إلى (IconData)
  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'self_improvement': return Icons.self_improvement;
      case 'whatshot': return Icons.whatshot;
      case 'emoji_events': return Icons.emoji_events;
      case 'star': return Icons.star;
      default: return Icons.help_outline;
    }
  }

  /// دالة لتحويل اسم اللون (String) إلى (Color)
  Color _getColor(String colorName) {
    switch (colorName) {
      case 'orange': return Colors.orange;
      case 'red': return Colors.red;
      case 'yellow': return Colors.yellow.shade700;
      case 'blue': return Colors.blue;
      default: return Colors.grey;
    }
  }
}