import "package:flutter/material.dart";
import "package:firebase_core/firebase_core.dart";
import "package:google_fonts/google_fonts.dart";
import "firebase_options.dart";
import "firebase_options_debug.dart";
import "firebase_options_release.dart";
import "config/app_config.dart";
import "pages/settlement_list_page.dart";
import "pages/login_page.dart";
import "utils/auth_manager.dart";

// 정산 앱 메인 진입점
// 
// 테스트 실행 방법:
// - 단위 테스트: flutter test test/models/ test/utils/ test/widgets/
// - 통합 테스트: flutter test test/integration/simple_ui_test.dart
// - 전체 테스트: ./test_runner.sh
// - 앱 실행: flutter run -d chrome
//
// 환경별 실행:
// - Debug: flutter run -d chrome --debug
// - Release: flutter run -d chrome --release

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 환경별 Firebase 설정
  await _initializeFirebase();
  
  // 디버그 정보 출력
  AppConfig.printDebugInfo();
  
  runApp(const MyApp());
}

/// 환경별 Firebase 초기화
Future<void> _initializeFirebase() async {
  if (AppConfig.isDebug) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptionsDebug.currentPlatform,
    );
  } else {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptionsRelease.currentPlatform,
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "정산 앱",
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF007AFF), // iOS Blue
          secondary: Color(0xFF34C759), // iOS Green
          surface: Color(0xFFF2F2F7), // iOS Light Gray
          background: Color(0xFFFFFFFF), // iOS White
          error: Color(0xFFFF3B30), // iOS Red
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFF000000), // iOS Black
          onBackground: Color(0xFF000000), // iOS Black
          onError: Colors.white,
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.notoSansKrTextTheme().copyWith(
          displayLarge: GoogleFonts.notoSansKr(fontSize: 34, fontWeight: FontWeight.w400),
          displayMedium: GoogleFonts.notoSansKr(fontSize: 28, fontWeight: FontWeight.w400),
          displaySmall: GoogleFonts.notoSansKr(fontSize: 22, fontWeight: FontWeight.w400),
          headlineLarge: GoogleFonts.notoSansKr(fontSize: 22, fontWeight: FontWeight.w400),
          headlineMedium: GoogleFonts.notoSansKr(fontSize: 20, fontWeight: FontWeight.w400),
          headlineSmall: GoogleFonts.notoSansKr(fontSize: 18, fontWeight: FontWeight.w400),
          titleLarge: GoogleFonts.notoSansKr(fontSize: 17, fontWeight: FontWeight.w400),
          titleMedium: GoogleFonts.notoSansKr(fontSize: 16, fontWeight: FontWeight.w500),
          titleSmall: GoogleFonts.notoSansKr(fontSize: 15, fontWeight: FontWeight.w500),
          bodyLarge: GoogleFonts.notoSansKr(fontSize: 17, fontWeight: FontWeight.w400),
          bodyMedium: GoogleFonts.notoSansKr(fontSize: 15, fontWeight: FontWeight.w400),
          bodySmall: GoogleFonts.notoSansKr(fontSize: 13, fontWeight: FontWeight.w400),
          labelLarge: GoogleFonts.notoSansKr(fontSize: 15, fontWeight: FontWeight.w500),
          labelMedium: GoogleFonts.notoSansKr(fontSize: 13, fontWeight: FontWeight.w500),
          labelSmall: GoogleFonts.notoSansKr(fontSize: 11, fontWeight: FontWeight.w500),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF2F2F7),
          foregroundColor: Color(0xFF000000),
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF007AFF),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
        cardTheme: CardTheme(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E5EA), width: 0.5),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF2F2F7),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
            home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthManager _authManager = AuthManager();

  @override
  void initState() {
    super.initState();
    // 테스트용 사용자 생성
    _authManager.createTestUsers();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: Stream.periodic(const Duration(milliseconds: 100))
          .map((_) => _authManager.isLoggedIn),
      builder: (context, snapshot) {
        final isLoggedIn = snapshot.data ?? false;
        
        if (isLoggedIn) {
          return const SettlementListPage();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
