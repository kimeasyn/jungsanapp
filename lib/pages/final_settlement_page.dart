import 'package:flutter/material.dart';
import '../models/game.dart';
import '../models/final_settlement.dart';
import '../models/settlement_detail.dart';
import '../utils/calculation_utils.dart';
import 'settlement_list_page.dart';

class FinalSettlementPage extends StatefulWidget {
  final List<Game> games;
  final List<String> users;

  const FinalSettlementPage({
    super.key,
    required this.games,
    required this.users,
  });

  @override
  State<FinalSettlementPage> createState() => _FinalSettlementPageState();
}

class _FinalSettlementPageState extends State<FinalSettlementPage> {
  late Map<String, int> _userBalances;
  late List<FinalSettlement> _finalSettlements;

  @override
  void initState() {
    super.initState();
    _calculateFinalSettlements();
  }

  void _calculateFinalSettlements() {
    // 각 유저별 잔액 계산
    _userBalances = Map.fromEntries(
      widget.users.map((user) => MapEntry(user, 0))
    );

    // 모든 게임의 정산을 합산
    for (final game in widget.games) {
      for (final settlement in game.settlements) {
        _userBalances[settlement.fromUser] = 
            _userBalances[settlement.fromUser]! - settlement.amount;
        _userBalances[settlement.toUser] = 
            _userBalances[settlement.toUser]! + settlement.amount;
      }
    }

    // 최종 정산 계산
    _finalSettlements = CalculationUtils.calculateOptimalSettlements(_userBalances);
  }

  List<SettlementDetail> _getSettlementDetails(String fromUser, String toUser) {
    List<SettlementDetail> details = [];
    
    // 주는 사람(fromUser)이 모든 게임에서 주거나 받은 모든 건을 표시
    for (final game in widget.games) {
      for (final settlement in game.settlements) {
        // 주는 사람이 관련된 모든 정산 건
        if (settlement.fromUser == fromUser || settlement.toUser == fromUser) {
          details.add(SettlementDetail(
            gameName: game.name,
            fromUser: settlement.fromUser,
            toUser: settlement.toUser,
            amount: settlement.amount,
          ));
        }
      }
    }
    
    return details;
  }

  void _showSettlementDetails(FinalSettlement settlement) {
    final details = _getSettlementDetails(settlement.fromUser, settlement.toUser);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${settlement.fromUser} → ${settlement.toUser}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '총 정산 금액: ${settlement.amount.toString().replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                )}원',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '상세 내역:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (details.isEmpty)
                const Text(
                  '상세 내역이 없습니다.',
                  style: TextStyle(color: Colors.grey),
                )
              else
                ...details.map((detail) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          detail.gameName,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${detail.fromUser} → ${detail.toUser}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        '${detail.amount.toString().replaceAllMapped(
                          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                          (Match m) => '${m[1]},',
                        )}원',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('최종 정산'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const SettlementListPage()),
              (route) => false,
            );
          },
          tooltip: '홈',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 요약 정보
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '정산 요약',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('총 게임 수: ${widget.games.length}개'),
                    Text('총 정산 건수: ${widget.games.fold(0, (sum, game) => sum + game.settlements.length)}건'),
                    Text('참여자 수: ${widget.users.length}명'),
                    const SizedBox(height: 16),
                    
                    // 각 사용자별 최종 정산결과
                    Text(
                      '각 사용자별 최종 정산결과',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.users.map((user) {
                      final balance = _userBalances[user] ?? 0;
                      final isPositive = balance > 0;
                      final isNegative = balance < 0;
                      final isZero = balance == 0;
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              '$user: ',
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              isZero 
                                  ? '0원'
                                  : '${isPositive ? '+' : ''}${balance.toString().replaceAllMapped(
                                      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                                      (Match m) => '${m[1]},',
                                    )}원',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isPositive 
                                    ? Colors.green[700]
                                    : isNegative 
                                        ? Colors.red[700]
                                        : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // 최종 정산 결과
            Text(
              '최종 정산 결과',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            Expanded(
              child: _finalSettlements.isEmpty
                  ? const Center(
                      child: Text(
                        '정산할 내용이 없습니다.\n모든 잔액이 0원입니다.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _finalSettlements.length,
                      itemBuilder: (context, index) {
                        final settlement = _finalSettlements[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text('${settlement.fromUser} → ${settlement.toUser}'),
                            subtitle: Text('${settlement.amount.toString().replaceAllMapped(
                              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                              (Match m) => '${m[1]},',
                            )}원'),
                            trailing: const Icon(Icons.info_outline, color: Colors.blue),
                            onTap: () => _showSettlementDetails(settlement),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
