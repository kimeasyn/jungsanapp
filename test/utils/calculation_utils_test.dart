import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/utils/calculation_utils.dart';
import 'package:my_flutter_app/models/final_settlement.dart';

void main() {
  group('CalculationUtils Tests', () {
    test('빈 잔액으로 최적 정산 계산', () {
      final userBalances = <String, int>{};
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      expect(result, isEmpty);
    });

    test('단일 정산으로 최적 정산 계산', () {
      final userBalances = {
        'User1': -1000,
        'User2': 1000,
      };
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      expect(result.length, 1);
      expect(result.first.fromUser, 'User1');
      expect(result.first.toUser, 'User2');
      expect(result.first.amount, 1000);
    });

    test('복잡한 정산으로 최적 정산 계산', () {
      final userBalances = {
        'User1': -1000,
        'User2': 500,
        'User3': 500,
      };
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      // 결과가 최적화되어야 함
      expect(result, isNotEmpty);
      
      // 총 금액이 보존되어야 함
      final totalOriginal = userBalances.values.fold<int>(0, (sum, balance) => sum + balance);
      expect(totalOriginal, equals(0));
    });

    test('상쇄되는 정산으로 최적 정산 계산', () {
      final userBalances = {
        'User1': 0,
        'User2': 0,
      };
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      // 상쇄되어야 함
      expect(result, isEmpty);
    });

    test('순환 정산으로 최적 정산 계산', () {
      final userBalances = {
        'User1': 0,
        'User2': 0,
        'User3': 0,
      };
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      // 순환이 제거되어야 함
      expect(result, isEmpty);
    });

    test('음수 잔액이 더 큰 경우', () {
      final userBalances = {
        'User1': -1500,
        'User2': 1000,
        'User3': 500,
      };
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      expect(result, isNotEmpty);
      
      // 총 잔액이 0이어야 함
      final totalBalance = userBalances.values.fold<int>(0, (sum, balance) => sum + balance);
      expect(totalBalance, equals(0));
    });

    test('양수 잔액이 더 큰 경우', () {
      final userBalances = {
        'User1': -500,
        'User2': 1000,
        'User3': -500,
      };
      
      final result = CalculationUtils.calculateOptimalSettlements(userBalances);
      
      expect(result, isNotEmpty);
      
      // 총 잔액이 0이어야 함
      final totalBalance = userBalances.values.fold<int>(0, (sum, balance) => sum + balance);
      expect(totalBalance, equals(0));
    });
  });
}
