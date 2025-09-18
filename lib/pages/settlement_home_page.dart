import 'package:flutter/material.dart';
import '../models/settlement_info.dart';
import '../models/game.dart';
import '../utils/date_utils.dart';
import 'game_list_page.dart';
import 'settlement_list_page.dart';
import 'final_settlement_page.dart';

class SettlementHomePage extends StatefulWidget {
  final SettlementInfo? settlementInfo;
  final Function(SettlementInfo)? onSave;

  const SettlementHomePage({
    super.key,
    this.settlementInfo,
    this.onSave,
  });

  @override
  State<SettlementHomePage> createState() => _SettlementHomePageState();
}

class _SettlementHomePageState extends State<SettlementHomePage> {
  final List<String> _users = [];
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _settlementNameController = TextEditingController();
  final List<Game> _games = [];

  @override
  void initState() {
    super.initState();
    if (widget.settlementInfo != null) {
      // 기존 정산 정보 로드
      _settlementNameController.text = widget.settlementInfo!.name;
      _users.addAll(widget.settlementInfo!.users);
      _games.addAll(widget.settlementInfo!.games);
    } else {
      // 새 정산 생성
      _settlementNameController.text = '${DateHelper.getTodayDate()}_정산1';
    }
  }

  @override
  void dispose() {
    _userController.dispose();
    _settlementNameController.dispose();
    super.dispose();
  }

  // 뒤로 가기할 때 저장 확인
  Future<bool> _onWillPop() async {
    if (_users.length >= 2 && _settlementNameController.text.trim().isNotEmpty) {
      // 저장되지 않은 변경사항이 있는지 확인
      return await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('저장하지 않고 나가시겠습니까?'),
          content: const Text('변경사항이 저장되지 않습니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('나가기'),
            ),
            TextButton(
              onPressed: () {
                _saveSettlement();
                Navigator.pop(context, true);
              },
              child: const Text('저장하고 나가기'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
          ],
        ),
      ) ?? false;
    }
    return true; // 정상적으로 뒤로 가기
  }

  void _addUser() {
    if (_userController.text.trim().isNotEmpty && _users.length < 4) {
      setState(() {
        _users.add(_userController.text.trim());
        _userController.clear();
      });
    }
  }

  void _removeUser(int index) {
    setState(() {
      _users.removeAt(index);
    });
  }

  void _navigateToGameList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameListPage(
          games: _games,
          users: _users,
          onUpdateGames: (games) {
            setState(() {
              _games.clear();
              _games.addAll(games);
            });
          },
          onSave: () {
            // 게임 목록에서 저장할 때 SettlementHomePage의 데이터도 업데이트
            _saveSettlement();
          },
        ),
      ),
    );
  }

  void _navigateToFinalSettlement() {
    if (_users.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('최소 2명 이상의 참여자가 필요합니다.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_games.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('게임을 먼저 추가해주세요.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 게임에 정산 데이터가 있는지 확인
    bool hasSettlements = _games.any((game) => game.settlements.isNotEmpty);
    if (!hasSettlements) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('게임에 정산 데이터를 먼저 입력해주세요.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FinalSettlementPage(
          games: _games,
          users: _users,
        ),
      ),
    );
  }

  void _saveSettlement() {
    if (_settlementNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('정산 이름을 입력해주세요')),
      );
      return;
    }

    if (_users.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 2명 이상의 참여자가 필요합니다')),
      );
      return;
    }

    final settlementInfo = SettlementInfo(
      id: widget.settlementInfo?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _settlementNameController.text.trim(),
      date: DateHelper.getTodayDate(),
      users: List.from(_users),
      games: List.from(_games),
      createdAt: widget.settlementInfo?.createdAt ?? DateTime.now(),
    );

    if (widget.onSave != null) {
      widget.onSave!(settlementInfo);
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장 중 오류가 발생했습니다')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.settlementInfo != null ? '정산 편집' : '새 정산 만들기'),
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
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveSettlement,
              tooltip: '저장',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 정산 정보 카드
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '정산 날짜',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        DateHelper.getTodayDate(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '정산 이름',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      TextField(
                        controller: _settlementNameController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: '정산 이름을 입력하세요',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '참여자: ${_users.length}/4명',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // 참여자 추가 섹션
              Text(
                '참여자 추가',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              
              if (_users.length < 4) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _userController,
                        decoration: const InputDecoration(
                          hintText: '이름을 입력하세요',
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _addUser(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _addUser,
                      child: const Text('추가'),
                    ),
                  ],
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Text(
                        '최대 4명까지 추가할 수 있습니다.',
                        style: TextStyle(color: Colors.orange[700]),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 24),
              
              // 참여자 목록
              if (_users.isNotEmpty) ...[
                Text(
                  '참여자 목록',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            child: Text(
                              _users[index][0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(_users[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeUser(index),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                
                // 게임 목록 버튼
                if (_users.length >= 2) ...[
                  Center(
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: _navigateToGameList,
                        icon: const Icon(Icons.games, size: 24),
                        label: Text(
                          '게임 목록 (${_games.length}개)',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // 최종 정산 버튼
                  Center(
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: _navigateToFinalSettlement,
                        icon: const Icon(Icons.calculate, size: 24),
                        label: const Text(
                          '최종 정산',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                          backgroundColor: Colors.green[600],
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: Colors.green.withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
