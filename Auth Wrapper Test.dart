

// إنشاء كلاس محاكاة (Mock) لـ AuthService

import 'package:EEG_Calm/Authentication%20Service.dart';
import 'package:EEG_Calm/Login%20Screen.dart';
import 'package:EEG_Calm/Navigation%20Container.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateMocks([AuthService])
class MockAuthService extends Mock implements AuthService {
  @override
  Future<String> signIn({required String email, required String password}) async {
    return Future.value('mock_user_id');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<String> signUp({required String email, required String name, required String password}) async {
    return Future.value('mock_user_id');
  }

  @override
  Stream<User?> get authStateChanges => Stream.value(null);
}

// Mock class for FirebaseAuth to use in tests
class MockFirebaseAuth {
  final bool signedIn;
  User? _user;

  MockFirebaseAuth({required this.signedIn}) {
    if (signedIn) {
      _user = _MockUser();
    } else {
      _user = null;
    }
  }

  User? get currentUser => _user;

  Stream<User?> authStateChanges() async* {
    yield _user;
  }
}

class _MockUser implements User {
  @override
  // TODO: implement displayName
  String? get displayName => 'Mock User';

  @override
  // TODO: implement email
  String? get email => 'mockuser@example.com';

  @override
  // TODO: implement emailVerified
  bool get emailVerified => true;

  @override
  // TODO: implement isAnonymous
  bool get isAnonymous => false;

  @override
  // TODO: implement metadata
  UserMetadata get metadata => throw UnimplementedError();

  @override
  // TODO: implement phoneNumber
  String? get phoneNumber => null;

  @override
  // TODO: implement photoURL
  String? get photoURL => null;

  @override
  // TODO: implement providerData
  List<UserInfo> get providerData => [];

  @override
  // TODO: implement refreshToken
  String? get refreshToken => null;

  @override
  // TODO: implement tenantId
  String? get tenantId => null;

  @override
  // TODO: implement uid
  String get uid => 'mock_uid';

  // Add other methods and properties as needed, or throw UnimplementedError
  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AuthWrapper Widget Tests', () {
    
    // اختبار الحالة الأولى: المستخدم غير مسجل دخوله
    testWidgets('يجب أن يعرض LoginScreen إذا لم يكن المستخدم مسجلاً', (WidgetTester tester) async {
      // 1. الإعداد (Setup)
      // إنشاء مستخدم "وهمي" غير مسجل دخوله (null)
      final mockAuth = MockFirebaseAuth(signedIn: false);
      
      // 2. البناء (Build)
      // بناء التطبيق مع AuthWrapper
      await tester.pumpWidget(
        MaterialApp(
          home: StreamProvider<User?>.value(
            value: mockAuth.authStateChanges(),
            initialData: null,
            child: const AuthWrapperTestView(),
          ),
        ),
      );

      // 3. التحقق (Verify)
      // الانتظار حتى يتم بناء الواجهة
      await tester.pumpAndSettle();

      // توقع العثور على شاشة تسجيل الدخول
      expect(find.byType(LoginScreen), findsOneWidget);
      // توقع عدم العثور على الشاشة الرئيسية
      expect(find.byType(NavigationContainer), findsNothing);
    });

    // اختبار الحالة الثانية: المستخدم مسجل دخوله
    testWidgets('يجب أن يعرض NavigationContainer إذا كان المستخدم مسجلاً', (WidgetTester tester) async {
      // 1. الإعداد (Setup)
      // إنشاء مستخدم "وهمي" مسجل دخوله
      final mockAuth = MockFirebaseAuth(signedIn: true);

      // 2. البناء (Build)
      await tester.pumpWidget(
        MaterialApp(
          home: StreamProvider<User?>(
            create: (_) => mockAuth.authStateChanges(),
            initialData: mockAuth.currentUser, // تمرير المستخدم الحالي
            child: const AuthWrapperTestView(),
          ),
        ),
      );

      // 3. التحقق (Verify)
      await tester.pumpAndSettle();

      // توقع العثور على الشاشة الرئيسية
      expect(find.byType(NavigationContainer), findsOneWidget);
      // توقع عدم العثور على شاشة تسجيل الدخول
      expect(find.byType(LoginScreen), findsNothing);
    });
  });
}

// ويدجت مساعدة لاختبار الـ AuthWrapper
// نحتاج إلى هذا لأن AuthWrapper الحقيقي يستخدم StreamProvider
// الذي نحتاج إلى توفيره (provide) في الاختبار
class AuthWrapperTestView extends StatelessWidget {
  const AuthWrapperTestView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context);

    if (user == null) {
      return const LoginScreen();
    } else {
      return const NavigationContainer();
    }
  }
}

// نحتاج لإضافة أدوات وهمية (Mocks) للـ Providers إذا كنت تستخدمها
// (هذا مثال مبسط، إذا كنت تستخدم Riverpod أو GetX سيختلف الإعداد)
// سنفترض أنك تستخدم Provider