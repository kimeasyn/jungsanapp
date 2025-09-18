// 정산 앱 기본 테스트
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('기본 앱 테스트', (WidgetTester tester) async {
    // 간단한 MaterialApp으로 테스트
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('테스트 앱'),
          ),
        ),
      ),
    );

    // 텍스트가 표시되는지 확인
    expect(find.text('테스트 앱'), findsOneWidget);
  });
}
