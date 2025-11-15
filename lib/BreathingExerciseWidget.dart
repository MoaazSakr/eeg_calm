import 'dart:async';
import 'package:EEG_Calm/Authentication%20Service.dart';
import 'package:flutter/material.dart';
import 'flutterAppColors.dart';

import 'package:cloud_firestore/cloud_firestore.dart'; // 1. استيراد Firestore

class BreathingExerciseWidget extends StatefulWidget {
  // 3. ❗️ إضافة متغير لاستقبال ID التنبيه
  final String alertId;
  
  const BreathingExerciseWidget({super.key, required this.alertId});

  @override
  State<BreathingExerciseWidget> createState() => _BreathingExerciseWidgetState();
}

class _BreathingExerciseWidgetState extends State<BreathingExerciseWidget>
    with TickerProviderStateMixin {
      
  late AnimationController _controller;
  Timer? _timer;

  // 4. ❗️ جلب خدمات Firebase
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String? _userId = AuthService().currentUser?.uid;

  // (بقية متغيرات الحالة كما هي)
  final List<String> _steps = ["استعد", "شهيق", "احبس", "زفير", "احبس"];
  final List<int> _durations = [2, 4, 4, 4, 2]; 
  int _currentStepIndex = 0; 
  int _countdown = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: _durations[_currentStepIndex]),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStep();
      }
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _nextStep() {
    // (الدالة كما هي)
    setState(() {
      _currentStepIndex = (_currentStepIndex + 1) % _steps.length;
      _controller.duration = Duration(seconds: _durations[_currentStepIndex]);
      _controller.reset();
      _startTimer(); 
    });
  }

  void _startTimer() {
    // (الدالة كما هي)
    _timer?.cancel(); 
    setState(() {
      _countdown = _durations[_currentStepIndex]; 
    });
    _controller.forward(); 
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  // 5. ❗️ دالة جديدة لحذف التنبيه عند الاكتمال
  void _completeAndRemoveAlert() {
    if (_userId == null) return;
    
    // 6. حذف المستند (التنبيه) من Firestore
    _db
        .collection('users')
        .doc(_userId)
        .collection('alerts')
        .doc(widget.alertId) // 7. استخدام الـ ID الذي تم تمريره
        .delete()
        .catchError((e) {
          // (اختياري) يمكنك إظهار رسالة خطأ إذا فشل الحذف
          debugPrint("Error deleting alert: $e");
        });
    
    // 8. إغلاق النافذة المنبثقة
    Navigator.of(context).pop();
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      height: MediaQuery.of(context).size.height * 0.7, 
      child: Column(
        children: [
          // (زر الإغلاق كما هو)
          Align(
            alignment: Alignment.topLeft,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const Spacer(),

          // (الدائرة المتحركة والعداد كما هو)
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              // ... (الكود كما هو) ...
            ),
          ),
          const SizedBox(height: 24),

          // (النصوص كما هي)
          Text(
            _steps[_currentStepIndex],
            // ... (الكود كما هو) ...
          ),
          // ... (الكود كما هو) ...
          
          const Spacer(),

          // 9. ❗️ تعديل الأزرار
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.red.shade300),
                    foregroundColor: Colors.red.shade400,
                  ),
                  child: const Text('إيقاف التمرين'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  // 10. ❗️ استدعاء دالة الحذف عند الضغط
                  onPressed: _completeAndRemoveAlert, 
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('اكتمل التمرين'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}