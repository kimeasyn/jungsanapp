import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/models/settlement.dart';

void main() {
  group('Settlement Model Tests', () {
    late Settlement testSettlement;

    setUp(() {
      testSettlement = Settlement(
        fromUser: 'User1',
        toUser: 'User2',
        amount: 1000,
      );
    });

    test('Settlement 생성 테스트', () {
      expect(testSettlement.fromUser, 'User1');
      expect(testSettlement.toUser, 'User2');
      expect(testSettlement.amount, 1000);
    });

    test('toJson 변환 테스트', () {
      final json = testSettlement.toJson();
      
      expect(json['fromUser'], 'User1');
      expect(json['toUser'], 'User2');
      expect(json['amount'], 1000);
    });

    test('fromJson 변환 테스트', () {
      final json = {
        'fromUser': 'User1',
        'toUser': 'User2',
        'amount': 1000,
      };

      final settlement = Settlement.fromJson(json);
      
      expect(settlement.fromUser, 'User1');
      expect(settlement.toUser, 'User2');
      expect(settlement.amount, 1000);
    });

    test('동등성 비교 테스트', () {
      final settlement1 = Settlement(
        fromUser: 'User1',
        toUser: 'User2',
        amount: 1000,
      );
      
      final settlement2 = Settlement(
        fromUser: 'User1',
        toUser: 'User2',
        amount: 1000,
      );

      expect(settlement1, equals(settlement2));
    });

    test('다른 값 비교 테스트', () {
      final settlement1 = Settlement(
        fromUser: 'User1',
        toUser: 'User2',
        amount: 1000,
      );
      
      final settlement2 = Settlement(
        fromUser: 'User1',
        toUser: 'User2',
        amount: 2000,
      );

      expect(settlement1, isNot(equals(settlement2)));
    });
  });
}

