import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/models/settlement_info.dart';
import 'package:my_flutter_app/models/game.dart';
import 'package:my_flutter_app/models/settlement.dart';

void main() {
  group('SettlementInfo Model Tests', () {
    late SettlementInfo testSettlementInfo;
    late Game testGame;

    setUp(() {
      testGame = Game(
        id: 1,
        name: 'Test Game',
        settlements: [
          Settlement(fromUser: 'User1', toUser: 'User2', amount: 1000),
          Settlement(fromUser: 'User2', toUser: 'User3', amount: 500),
        ],
      );

      testSettlementInfo = SettlementInfo(
        id: 'test_id',
        name: 'Test Settlement',
        date: '2024-01-01',
        users: ['User1', 'User2', 'User3'],
        games: [testGame],
        createdAt: DateTime(2024, 1, 1),
      );
    });

    test('SettlementInfo 생성 테스트', () {
      expect(testSettlementInfo.id, 'test_id');
      expect(testSettlementInfo.name, 'Test Settlement');
      expect(testSettlementInfo.date, '2024-01-01');
      expect(testSettlementInfo.users, ['User1', 'User2', 'User3']);
      expect(testSettlementInfo.games.length, 1);
      expect(testSettlementInfo.createdAt, DateTime(2024, 1, 1));
    });

    test('toJson 변환 테스트', () {
      final json = testSettlementInfo.toJson();
      
      expect(json['id'], 'test_id');
      expect(json['name'], 'Test Settlement');
      expect(json['date'], '2024-01-01');
      expect(json['users'], ['User1', 'User2', 'User3']);
      expect(json['games'], isA<List>());
      expect(json['createdAt'], DateTime(2024, 1, 1).toIso8601String());
    });

    test('fromJson 변환 테스트', () {
      final json = {
        'id': 'test_id',
        'name': 'Test Settlement',
        'date': '2024-01-01',
        'users': ['User1', 'User2', 'User3'],
        'games': [
          {
            'id': 1,
            'name': 'Test Game',
            'settlements': [
              {'fromUser': 'User1', 'toUser': 'User2', 'amount': 1000},
              {'fromUser': 'User2', 'toUser': 'User3', 'amount': 500},
            ],
          }
        ],
        'createdAt': DateTime(2024, 1, 1).toIso8601String(),
      };

      final settlementInfo = SettlementInfo.fromJson(json);
      
      expect(settlementInfo.id, 'test_id');
      expect(settlementInfo.name, 'Test Settlement');
      expect(settlementInfo.date, '2024-01-01');
      expect(settlementInfo.users, ['User1', 'User2', 'User3']);
      expect(settlementInfo.games.length, 1);
      expect(settlementInfo.games.first.name, 'Test Game');
      expect(settlementInfo.games.first.settlements.length, 2);
      expect(settlementInfo.createdAt, DateTime(2024, 1, 1));
    });

    test('빈 게임 목록으로 생성 테스트', () {
      final emptySettlementInfo = SettlementInfo(
        id: 'empty_id',
        name: 'Empty Settlement',
        date: '2024-01-01',
        users: ['User1', 'User2'],
        games: [],
        createdAt: DateTime(2024, 1, 1),
      );

      expect(emptySettlementInfo.games, isEmpty);
      expect(emptySettlementInfo.users.length, 2);
    });
  });
}
