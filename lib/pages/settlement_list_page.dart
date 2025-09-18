import 'package:flutter/material.dart';
import '../models/settlement_info.dart';
import '../utils/date_utils.dart';
import '../utils/settlement_manager.dart';
import '../utils/auth_manager.dart';
import 'settlement_home_page.dart';
import 'login_page.dart';

class SettlementListPage extends StatefulWidget {
  const SettlementListPage({super.key});

  @override
  State<SettlementListPage> createState() => _SettlementListPageState();
}

class _SettlementListPageState extends State<SettlementListPage> {
  final SettlementManager _settlementManager = SettlementManager();
  final AuthManager _authManager = AuthManager();

  @override
  void initState() {
    super.initState();
    // 빈 상태로 시작 (실제로는 저장소에서 로드)
  }

  // 테스트용 정산 데이터 생성
  Future<void> _addTestSettlement() async {
    if (_authManager.currentUser == null) return;
    
    try {
      await _settlementManager.addSettlement(_authManager.currentUser!.id, SettlementInfo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '테스트 정산 1',
        date: DateHelper.getTodayDate(),
        users: ['사용자1', '사용자2', '사용자3'],
        games: [],
        createdAt: DateTime.now(),
      ));
      
      await _settlementManager.addSettlement(_authManager.currentUser!.id, SettlementInfo(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        name: '테스트 정산 2',
        date: DateHelper.getTodayDate(),
        users: ['사용자A', '사용자B'],
        games: [],
        createdAt: DateTime.now(),
      ));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('테스트 정산 2개가 추가되었습니다!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('오류: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _createNewSettlement() {
    if (_authManager.currentUser == null) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettlementHomePage(
          onSave: (settlementInfo) async {
            await _settlementManager.addSettlement(_authManager.currentUser!.id, settlementInfo);
            if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  void _editSettlement(SettlementInfo settlement) {
    if (_authManager.currentUser == null) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettlementHomePage(
          settlementInfo: settlement,
          onSave: (updatedSettlement) async {
            await _settlementManager.updateSettlement(_authManager.currentUser!.id, updatedSettlement);
            if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  void _deleteSettlement(SettlementInfo settlement) {
    if (_authManager.currentUser == null) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('정산 삭제'),
        content: Text('${settlement.name}을(를) 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              await _settlementManager.deleteSettlement(_authManager.currentUser!.id, settlement.id);
              if (mounted) {
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('로그아웃하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              _authManager.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('로그아웃'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_authManager.currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('정산 관리'),
            Text(
              '${_authManager.currentUser!.name}님',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: _addTestSettlement,
            tooltip: '테스트 데이터 추가',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('로그아웃'),
                  ],
                ),
              ),
            ],
            child: const Icon(Icons.account_circle),
          ),
        ],
      ),
      body: StreamBuilder<List<SettlementInfo>>(
        stream: _settlementManager.getSettlementsStream(_authManager.currentUser!.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('오류가 발생했습니다: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            );
          }

          final settlements = snapshot.data ?? [];
          
          if (settlements.isEmpty) {
            return Center(
              child: GestureDetector(
                onTap: _createNewSettlement,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '정산이 없습니다',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '새로운 정산을 만들어\n친구들과 정산을 시작해보세요!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '새 정산 만들기',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // 디버그 정보 표시
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16.0),
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  border: Border.all(color: Colors.blue[200]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '디버그 정보',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('총 정산 개수: ${settlements.length}개'),
                    Text('정산 ID 목록: ${settlements.map((s) => s.id).join(', ')}'),
                  ],
                ),
              ),
              // 정산 목록
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: settlements.length,
                  itemBuilder: (context, index) {
                    final settlement = settlements[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16.0),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF007AFF),
                          radius: 20,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        title: Text(
                          settlement.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF000000),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: const Color(0xFF8E8E93),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                settlement.date,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFF8E8E93),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.people,
                                size: 16,
                                color: const Color(0xFF8E8E93),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${settlement.users.length}명',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFF8E8E93),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.games,
                                size: 16,
                                color: const Color(0xFF8E8E93),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${settlement.games.length}개',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFF8E8E93),
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F2F7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.edit, color: Color(0xFF007AFF)),
                                onPressed: () => _editSettlement(settlement),
                                iconSize: 20,
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F2F7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.delete, color: Color(0xFFFF3B30)),
                                onPressed: () => _deleteSettlement(settlement),
                                iconSize: 20,
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: () => _editSettlement(settlement),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewSettlement,
        icon: const Icon(Icons.add),
        label: const Text('새 정산 만들기'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
