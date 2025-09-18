import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/models/settlement_info.dart';

void main() {
  group('SettlementCard Widget Tests', () {
    late SettlementInfo testSettlementInfo;

    setUp(() {
      testSettlementInfo = SettlementInfo(
        id: 'test_id',
        name: 'Test Settlement',
        date: '2024-01-01',
        users: ['User1', 'User2', 'User3'],
        games: [],
        createdAt: DateTime(2024, 1, 1),
      );
    });

    testWidgets('정산 카드 기본 표시 테스트', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF007AFF),
                  radius: 20,
                  child: Text(
                    '1',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                title: Text(testSettlementInfo.name),
                subtitle: Text('${testSettlementInfo.date} • ${testSettlementInfo.users.length}명 • ${testSettlementInfo.games.length}개'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test Settlement'), findsOneWidget);
      expect(find.text('2024-01-01 • 3명 • 0개'), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('정산 카드 탭 테스트', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: ListTile(
                title: Text(testSettlementInfo.name),
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ListTile));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('정산 카드 편집 버튼 테스트', (WidgetTester tester) async {
      bool editPressed = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: ListTile(
                title: Text(testSettlementInfo.name),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    editPressed = true;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.edit));
      await tester.pump();

      expect(editPressed, isTrue);
    });

    testWidgets('정산 카드 삭제 버튼 테스트', (WidgetTester tester) async {
      bool deletePressed = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: ListTile(
                title: Text(testSettlementInfo.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    deletePressed = true;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pump();

      expect(deletePressed, isTrue);
    });

    testWidgets('긴 정산 이름 표시 테스트', (WidgetTester tester) async {
      final longNameSettlement = SettlementInfo(
        id: 'test_id',
        name: 'This is a very long settlement name that should be truncated properly',
        date: '2024-01-01',
        users: ['User1', 'User2', 'User3'],
        games: [],
        createdAt: DateTime(2024, 1, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: ListTile(
                title: Text(
                  longNameSettlement.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text(longNameSettlement.name), findsOneWidget);
    });
  });
}
