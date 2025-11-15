import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream للاستماع إلى تغييرات حالة المصادقة (لمعرفة ما إذا كان المستخدم مسجلاً أم لا)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // جلب المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  /// تسجيل الدخول
  Future<String> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "Success";
    } on FirebaseAuthException catch (e) {
      // إرجاع رسالة خطأ مفهومة
      if (e.code == 'user-not-found') {
        return 'لم يتم العثور على مستخدم بهذا البريد الإلكتروني.';
      } else if (e.code == 'wrong-password') {
        return 'كلمة المرور غير صحيحة.';
      } else {
        return 'حدث خطأ غير معروف. حاول مرة أخرى.';
      }
    } catch (e) {
      return 'حدث خطأ: ${e.toString()}';
    }
  }

  /// إنشاء حساب جديد
  Future<String> signUp({required String name, required String email, required String password}) async {
    try {
      // 1. إنشاء المستخدم في Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;

      if (user != null) {
        // 2. تحديث اسم المستخدم (اختياري ولكنه جيد)
        await user.updateDisplayName(name);

        // 3. حفظ معلومات المستخدم الإضافية في Firestore
        // هذا هو المكان الذي نربط فيه Auth بـ "الملف الشخصي"
        await _db.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'joinDate': FieldValue.serverTimestamp(), // تاريخ الانضمام
          'uid': user.uid,
        });
        
        return "Success";
      }
      return "Error creating user";

    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'كلمة المرور ضعيفة جداً.';
      } else if (e.code == 'email-already-in-use') {
        return 'هذا البريد الإلكتروني مستخدم بالفعل.';
      } else {
        // ❗️ تعديل: إظهار رسالة خطأ أوضح للمساعدة في تصحيح الأخطاء
        // سيعرض هذا الخطأ الفعلي من Firebase (مثل "operation-not-allowed")
        return e.message ?? 'حدث خطأ غير معروف من Firebase.';
      }
    } catch (e) {
      return 'حدث خطأ: ${e.toString()}';
    }
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }
}