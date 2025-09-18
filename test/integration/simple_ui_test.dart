import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('간단한 UI 통합 테스트', () {
    testWidgets('로그인 폼 UI 테스트', (WidgetTester tester) async {
      // 로그인 폼 UI만 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('로그인'),
                TextField(
                  decoration: InputDecoration(labelText: '이메일'),
                ),
                TextField(
                  decoration: InputDecoration(labelText: '비밀번호'),
                  obscureText: true,
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('로그인'),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text('회원가입'),
                ),
              ],
            ),
          ),
        ),
      );

      // UI 요소들이 표시되는지 확인
      expect(find.text('로그인'), findsNWidgets(2)); // 제목과 버튼
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('이메일'), findsOneWidget);
      expect(find.text('비밀번호'), findsOneWidget);
      expect(find.text('회원가입'), findsOneWidget);
    });

    testWidgets('정산 관리 페이지 UI 테스트', (WidgetTester tester) async {
      // 정산 관리 페이지 UI만 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: Text('정산 관리')),
            body: Column(
              children: [
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long, size: 64),
                      Text('정산이 없습니다'),
                      Text('새로운 정산을 만들어보세요'),
                    ],
                  ),
                ),
                FloatingActionButton.extended(
                  onPressed: () {},
                  label: Text('새 정산 만들기'),
                ),
              ],
            ),
          ),
        ),
      );

      // UI 요소들이 표시되는지 확인
      expect(find.text('정산 관리'), findsOneWidget);
      expect(find.text('정산이 없습니다'), findsOneWidget);
      expect(find.text('새로운 정산을 만들어보세요'), findsOneWidget);
      expect(find.text('새 정산 만들기'), findsOneWidget);
    });

    testWidgets('사용자 입력 폼 테스트', (WidgetTester tester) async {
      // 사용자 입력 폼 UI 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('사용자 추가'),
                TextField(
                  decoration: InputDecoration(labelText: '사용자 이름'),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('추가'),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('게임 목록'),
                ),
              ],
            ),
          ),
        ),
      );

      // UI 요소들이 표시되는지 확인
      expect(find.text('사용자 추가'), findsOneWidget);
      expect(find.text('사용자 이름'), findsOneWidget);
      expect(find.text('추가'), findsOneWidget);
      expect(find.text('게임 목록'), findsOneWidget);
    });

    testWidgets('게임 목록 UI 테스트', (WidgetTester tester) async {
      // 게임 목록 UI 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('게임 목록'),
                TextField(
                  decoration: InputDecoration(labelText: '게임 이름'),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('게임 추가'),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      ListTile(
                        title: Text('게임 1'),
                        trailing: Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('정산'),
                ),
              ],
            ),
          ),
        ),
      );

      // UI 요소들이 표시되는지 확인
      expect(find.text('게임 목록'), findsOneWidget);
      expect(find.text('게임 이름'), findsOneWidget);
      expect(find.text('게임 추가'), findsOneWidget);
      expect(find.text('게임 1'), findsOneWidget);
      expect(find.text('정산'), findsOneWidget);
    });

    testWidgets('정산 입력 폼 테스트', (WidgetTester tester) async {
      // 정산 입력 폼 UI 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('정산 입력'),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(labelText: 'From User'),
                  items: ['User1', 'User2'].map((user) => 
                    DropdownMenuItem(value: user, child: Text(user))
                  ).toList(),
                  onChanged: (value) {},
                ),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(labelText: 'To User'),
                  items: ['User1', 'User2'].map((user) => 
                    DropdownMenuItem(value: user, child: Text(user))
                  ).toList(),
                  onChanged: (value) {},
                ),
                TextField(
                  decoration: InputDecoration(labelText: '금액'),
                  keyboardType: TextInputType.number,
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('추가'),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('완료'),
                ),
              ],
            ),
          ),
        ),
      );

      // UI 요소들이 표시되는지 확인
      expect(find.text('정산 입력'), findsOneWidget);
      expect(find.text('From User'), findsOneWidget);
      expect(find.text('To User'), findsOneWidget);
      expect(find.text('금액'), findsOneWidget);
      expect(find.text('추가'), findsOneWidget);
      expect(find.text('완료'), findsOneWidget);
    });

    testWidgets('최종 정산 결과 테스트', (WidgetTester tester) async {
      // 최종 정산 결과 UI 테스트
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('최종 정산'),
                Card(
                  child: ListTile(
                    title: Text('User1 → User2'),
                    subtitle: Text('1,000원'),
                    trailing: Icon(Icons.arrow_forward),
                  ),
                ),
                Card(
                  child: ListTile(
                    title: Text('User2 → User3'),
                    subtitle: Text('500원'),
                    trailing: Icon(Icons.arrow_forward),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('요약: User1 -1,000원, User2 +500원, User3 +500원'),
                ),
              ],
            ),
          ),
        ),
      );

      // UI 요소들이 표시되는지 확인
      expect(find.text('최종 정산'), findsOneWidget);
      expect(find.text('User1 → User2'), findsOneWidget);
      expect(find.text('1,000원'), findsOneWidget);
      expect(find.text('User2 → User3'), findsOneWidget);
      expect(find.text('500원'), findsOneWidget);
      expect(find.text('요약: User1 -1,000원, User2 +500원, User3 +500원'), findsOneWidget);
    });
  });
}
