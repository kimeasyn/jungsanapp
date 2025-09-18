import "../models/final_settlement.dart";

class CalculationUtils {
  static List<FinalSettlement> calculateOptimalSettlements(
    Map<String, int> userBalances
  ) {
    List<FinalSettlement> settlements = [];
    
    // 각 유저의 잔액을 복사하여 수정
    Map<String, int> remainingBalances = Map.from(userBalances);
    
    // 모든 정산이 완료될 때까지 반복
    while (true) {
      // 현재 남은 잔액이 있는 유저들 찾기
      List<MapEntry<String, int>> creditors = [];
      List<MapEntry<String, int>> debtors = [];
      
      for (final entry in remainingBalances.entries) {
        if (entry.value > 0) {
          creditors.add(entry);
        } else if (entry.value < 0) {
          debtors.add(entry);
        }
      }
      
      // 정산할 사람이 없으면 종료
      if (creditors.isEmpty || debtors.isEmpty) {
        break;
      }
      
      // 가장 큰 양수 잔액(받을 돈)과 가장 큰 음수 잔액(줄 돈) 찾기
      String receiver = creditors.first.key;
      String giver = debtors.first.key;
      
      for (final entry in creditors) {
        if (entry.value > remainingBalances[receiver]!) {
          receiver = entry.key;
        }
      }
      
      for (final entry in debtors) {
        if (entry.value < remainingBalances[giver]!) {
          giver = entry.key;
        }
      }
      
      final receiverBalance = remainingBalances[receiver]!;
      final giverBalance = remainingBalances[giver]!;
      
      // 정산 금액 계산
      final cal = receiverBalance + giverBalance;
      int amount = giverBalance.abs();
      
      if (cal > 0) {
        remainingBalances[receiver] = cal;
        remainingBalances[giver] = 0;
      } else if (cal < 0) {
        amount = receiverBalance;
        remainingBalances[receiver] = 0;
        remainingBalances[giver] = cal;
      } else {
        remainingBalances[receiver] = 0;
        remainingBalances[giver] = 0;
      }
      
      if (amount > 0) {
        settlements.add(FinalSettlement(
          fromUser: giver,
          toUser: receiver,
          amount: amount,
        ));
      }
    }
    
    return settlements;
  }
}
