import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/main.dart' as app;
import 'package:my_flutter_app/pages/login_page.dart';
import 'package:my_flutter_app/pages/settlement_list_page.dart';

void main() {
  group('앱 통합 플로우 테스트', () {
    testWidgets('로그인 페이지 기본 표시 테스트', (WidgetTester tester) async {
      // 로그인 페이지만 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(),
        ),
      );

      // 로그인 페이지 요소들이 표시되는지 확인
      expect(find.text('로그인'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2)); // 이메일, 비밀번호 필드
      expect(find.text('회원가입'), findsOneWidget);
    });

    testWidgets('정산 목록 페이지 기본 표시 테스트', (WidgetTester tester) async {
      // 정산 목록 페이지만 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: SettlementListPage(),
        ),
      );

      // 정산 목록 페이지 요소들이 표시되는지 확인
      expect(find.text('정산 관리'), findsOneWidget);
      expect(find.text('새 정산 만들기'), findsOneWidget);
    });

    testWidgets('로그인 폼 입력 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(),
        ),
      );

      // 이메일 입력
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.pump();

      // 비밀번호 입력
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.pump();

      // 입력된 값 확인
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.text('password123'), findsOneWidget);
    });

    testWidgets('로그인 버튼 탭 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(),
        ),
      );

      // 로그인 버튼이 존재하는지 확인
      expect(find.text('로그인'), findsOneWidget);

      // 로그인 버튼 탭 (실제 로그인은 Firebase 의존성으로 인해 테스트하지 않음)
      await tester.tap(find.text('로그인'));
      await tester.pump();
    });

    testWidgets('회원가입 버튼 탭 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(),
        ),
      );

      // 회원가입 버튼이 존재하는지 확인
      expect(find.text('회원가입'), findsOneWidget);

      // 회원가입 버튼 탭
      await tester.tap(find.text('회원가입'));
      await tester.pump();
    });

    testWidgets('정산 목록 빈 상태 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SettlementListPage(),
        ),
      );

      // 빈 상태 메시지가 표시되는지 확인
      expect(find.text('정산이 없습니다'), findsOneWidget);
      expect(find.text('새로운 정산을 만들어'), findsOneWidget);
    });

    testWidgets('새 정산 만들기 버튼 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SettlementListPage(),
        ),
      );

      // 새 정산 만들기 버튼이 존재하는지 확인
      expect(find.text('새 정산 만들기'), findsOneWidget);

      // 버튼 탭
      await tester.tap(find.text('새 정산 만들기'));
      await tester.pump();
    });
  });
}

