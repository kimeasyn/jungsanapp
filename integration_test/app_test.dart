import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:my_flutter_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('정산 앱 통합 테스트', () {
    testWidgets('앱 시작 및 로그인 플로우 테스트', (WidgetTester tester) async {
      // 앱 시작
      app.main();
      await tester.pumpAndSettle();

      // 로그인 페이지가 표시되는지 확인
      expect(find.text('로그인'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2)); // 이메일, 비밀번호 필드

      // 이메일 입력
      await tester.enterText(find.byType(TextField).first, 'test1@example.com');
      await tester.pump();

      // 비밀번호 입력
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.pump();

      // 로그인 버튼 탭
      await tester.tap(find.text('로그인'));
      await tester.pumpAndSettle();

      // 정산 관리 페이지로 이동했는지 확인
      expect(find.text('정산 관리'), findsOneWidget);
      expect(find.text('테스트 사용자1님'), findsOneWidget);
    });

    testWidgets('새 정산 생성 플로우 테스트', (WidgetTester tester) async {
      // 앱 시작 및 로그인
      app.main();
      await tester.pumpAndSettle();

      // 로그인
      await tester.enterText(find.byType(TextField).first, 'test1@example.com');
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.tap(find.text('로그인'));
      await tester.pumpAndSettle();

      // 새 정산 만들기 버튼 탭
      await tester.tap(find.text('새 정산 만들기'));
      await tester.pumpAndSettle();

      // 정산 생성 페이지로 이동했는지 확인
      expect(find.text('정산 만들기'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget); // 정산 이름 입력 필드

      // 정산 이름 입력
      await tester.enterText(find.byType(TextField), '테스트 정산');
      await tester.pump();

      // 사용자 추가
      await tester.enterText(find.byType(TextField).last, '사용자1');
      await tester.tap(find.text('추가'));
      await tester.pump();

      await tester.enterText(find.byType(TextField).last, '사용자2');
      await tester.tap(find.text('추가'));
      await tester.pump();

      // 사용자가 추가되었는지 확인
      expect(find.text('사용자1'), findsOneWidget);
      expect(find.text('사용자2'), findsOneWidget);

      // 게임 목록 버튼이 나타나는지 확인
      expect(find.text('게임 목록'), findsOneWidget);
    });

    testWidgets('정산 삭제 플로우 테스트', (WidgetTester tester) async {
      // 앱 시작 및 로그인
      app.main();
      await tester.pumpAndSettle();

      // 로그인
      await tester.enterText(find.byType(TextField).first, 'test1@example.com');
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.tap(find.text('로그인'));
      await tester.pumpAndSettle();

      // 테스트 데이터 추가
      await tester.tap(find.byIcon(Icons.bug_report));
      await tester.pumpAndSettle();

      // 정산이 추가되었는지 확인
      expect(find.text('테스트 정산 1'), findsOneWidget);

      // 삭제 버튼 탭
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // 삭제 확인 다이얼로그가 나타나는지 확인
      expect(find.text('정산 삭제'), findsOneWidget);
      expect(find.text('테스트 정산 1을(를) 삭제하시겠습니까?'), findsOneWidget);

      // 삭제 확인
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      // 정산이 삭제되었는지 확인
      expect(find.text('테스트 정산 1'), findsNothing);
    });

    testWidgets('로그아웃 플로우 테스트', (WidgetTester tester) async {
      // 앱 시작 및 로그인
      app.main();
      await tester.pumpAndSettle();

      // 로그인
      await tester.enterText(find.byType(TextField).first, 'test1@example.com');
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.tap(find.text('로그인'));
      await tester.pumpAndSettle();

      // 사용자 메뉴 탭
      await tester.tap(find.byIcon(Icons.account_circle));
      await tester.pumpAndSettle();

      // 로그아웃 메뉴 항목 탭
      await tester.tap(find.text('로그아웃'));
      await tester.pumpAndSettle();

      // 로그아웃 확인 다이얼로그가 나타나는지 확인
      expect(find.text('로그아웃'), findsOneWidget);
      expect(find.text('로그아웃하시겠습니까?'), findsOneWidget);

      // 로그아웃 확인
      await tester.tap(find.text('로그아웃'));
      await tester.pumpAndSettle();

      // 로그인 페이지로 돌아갔는지 확인
      expect(find.text('로그인'), findsOneWidget);
    });

    testWidgets('빈 정산 목록 상태 테스트', (WidgetTester tester) async {
      // 앱 시작 및 로그인
      app.main();
      await tester.pumpAndSettle();

      // 로그인
      await tester.enterText(find.byType(TextField).first, 'test1@example.com');
      await tester.enterText(find.byType(TextField).last, '1234');
      await tester.tap(find.text('로그인'));
      await tester.pumpAndSettle();

      // 빈 상태 메시지가 표시되는지 확인
      expect(find.text('정산이 없습니다'), findsOneWidget);
      expect(find.text('새로운 정산을 만들어\n친구들과 정산을 시작해보세요!'), findsOneWidget);
      expect(find.text('새 정산 만들기'), findsOneWidget);

      // 빈 상태에서 새 정산 만들기 버튼 탭
      await tester.tap(find.text('새 정산 만들기'));
      await tester.pumpAndSettle();

      // 정산 생성 페이지로 이동했는지 확인
      expect(find.text('정산 만들기'), findsOneWidget);
    });
  });
}

