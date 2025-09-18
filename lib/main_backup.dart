import 'package:flutter/material.dart';

// 정산 데이터 모델
class Settlement {
  final String fromUser;
  final String toUser;
  final int amount;

  Settlement({
    required this.fromUser,
    required this.toUser,
    required this.amount,
  });
}

// 게임 데이터 모델
class Game {
  final int id;
  final String name;
  List<Settlement> settlements;

  Game({
    required this.id,
    required this.name,
    required this.settlements,
  });
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '정산 앱',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SettlementListPage(),
    );
  }
}

// 정산 정보 데이터 모델
class SettlementInfo {
  final String id;
  final String name;
  final String date;
  final List<String> users;
  final List<Game> games;
  final DateTime createdAt;

  SettlementInfo({
    required this.id,
    required this.name,
    required this.date,
    required this.users,
    required this.games,
    required this.createdAt,
  });
}

// 정산 리스트 페이지
class SettlementListPage extends StatefulWidget {
  const SettlementListPage({super.key});

  @override
  State<SettlementListPage> createState() => _SettlementListPageState();
}

class _SettlementListPageState extends State<SettlementListPage> {
  final List<SettlementInfo> _settlements = [];

  @override
  void initState() {
    super.initState();
    // 빈 상태로 시작 (실제로는 저장소에서 로드)
  }

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.year}년 ${now.month}월 ${now.day}일';
  }

  void _createNewSettlement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettlementHomePage(
          onSave: (settlementInfo) {
            setState(() {
              _settlements.add(settlementInfo);
            });
          },
        ),
      ),
    );
  }

  void _editSettlement(SettlementInfo settlement) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettlementHomePage(
          settlementInfo: settlement,
          onSave: (updatedSettlement) {
            setState(() {
              final index = _settlements.indexWhere((s) => s.id == settlement.id);
              if (index != -1) {
                _settlements[index] = updatedSettlement;
              }
            });
          },
        ),
      ),
    );
  }

  void _deleteSettlement(SettlementInfo settlement) {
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
            onPressed: () {
              setState(() {
                _settlements.removeWhere((s) => s.id == settlement.id);
              });
              Navigator.pop(context);
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('정산 관리'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _settlements.isEmpty
          ? Center(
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
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _settlements.length,
              itemBuilder: (context, index) {
                final settlement = _settlements[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      settlement.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('날짜: ${settlement.date}'),
                        Text('참여자: ${settlement.users.length}명'),
                        Text('게임: ${settlement.games.length}개'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editSettlement(settlement),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteSettlement(settlement),
                        ),
                      ],
                    ),
                    onTap: () => _editSettlement(settlement),
                  ),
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
      _settlementNameController.text = '${_getTodayDate()}_정산1';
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

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.year}년 ${now.month}월 ${now.day}일';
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
      date: _getTodayDate(),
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
                      _getTodayDate(),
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
              ],
            ],
          ],
        ),
      ),
      ),
    );
  }
}

// 게임 목록 페이지
class GameListPage extends StatefulWidget {
  final List<Game> games;
  final List<String> users;
  final Function(List<Game>) onUpdateGames;
  final VoidCallback? onSave;

  const GameListPage({
    super.key,
    required this.games,
    required this.users,
    required this.onUpdateGames,
    this.onSave,
  });

  @override
  State<GameListPage> createState() => _GameListPageState();
}

class _GameListPageState extends State<GameListPage> {
  late List<Game> _games;

  @override
  void initState() {
    super.initState();
    _games = List.from(widget.games);
  }

  void _addGame() {
    if (_games.length < 100) {
      setState(() {
        _games.add(Game(
          id: _games.length + 1,
          name: '게임${_games.length + 1}',
          settlements: [],
        ));
      });
      widget.onUpdateGames(_games);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('최대 100개까지 게임을 추가할 수 있습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToFinalSettlement() {
    // 정산이 있는 게임이 있는지 확인
    bool hasSettlements = _games.any((game) => game.settlements.isNotEmpty);
    
    if (!hasSettlements) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('정산이 있는 게임이 없습니다. 게임에 정산을 추가해주세요.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 정산 저장
    _saveSettlement();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FinalSettlementPage(
          games: _games,
          users: widget.users,
        ),
      ),
    );
  }

  void _saveSettlement() {
    // 부모 페이지에 게임 업데이트 알림
    widget.onUpdateGames(_games);
    
    // SettlementHomePage의 저장 콜백 호출
    if (widget.onSave != null) {
      widget.onSave!();
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('정산이 저장되었습니다'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeGame(int index) {
    setState(() {
      _games.removeAt(index);
      // ID 재정렬
      for (int i = 0; i < _games.length; i++) {
        _games[i] = Game(
          id: i + 1,
          name: '게임${i + 1}',
          settlements: _games[i].settlements,
        );
      }
    });
    widget.onUpdateGames(_games);
  }

  void _navigateToGameSettlement(int gameIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameSettlementPage(
          game: _games[gameIndex],
          users: widget.users,
          onUpdateSettlements: (settlements) {
            setState(() {
              _games[gameIndex].settlements = settlements;
            });
            widget.onUpdateGames(_games);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('게임 목록'),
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
            // 게임 추가 버튼
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '게임 목록 (${_games.length}/100)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addGame,
                  icon: const Icon(Icons.add),
                  label: const Text('게임 추가'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _games.length >= 100 ? Colors.grey : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // 게임 목록
            Expanded(
              child: _games.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.games,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            '아직 게임이 없습니다.\n게임을 추가해보세요!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _games.length,
                      itemBuilder: (context, index) {
                        final game = _games[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green,
                              child: Text(
                                '${game.id}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(game.name),
                            subtitle: Text('정산 ${game.settlements.length}건'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _removeGame(index),
                                ),
                                const Icon(Icons.arrow_forward_ios),
                              ],
                            ),
                            onTap: () => _navigateToGameSettlement(index),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToFinalSettlement,
        icon: const Icon(Icons.calculate),
        label: const Text('정산'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

// 게임 정산 페이지
class GameSettlementPage extends StatefulWidget {
  final Game game;
  final List<String> users;
  final Function(List<Settlement>) onUpdateSettlements;

  const GameSettlementPage({
    super.key,
    required this.game,
    required this.users,
    required this.onUpdateSettlements,
  });

  @override
  State<GameSettlementPage> createState() => _GameSettlementPageState();
}

class _GameSettlementPageState extends State<GameSettlementPage> {
  final List<Settlement> _settlements = [];
  String? _selectedToUser; // 받는 사람 (1명 고정)
  String? _selectedFromUser; // 보내는 사람
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _editAmountController = TextEditingController();
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _settlements.addAll(widget.game.settlements);
    
    // 기존 정산이 있으면 받는 사람을 첫 번째 정산의 받는 사람으로 설정
    if (_settlements.isNotEmpty) {
      _selectedToUser = _settlements.first.toUser;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _editAmountController.dispose();
    super.dispose();
  }

  // 보내는 사람 목록에서 받는 사람 제외
  List<String> get _availableFromUsers {
    if (_selectedToUser == null) return [];
    return widget.users.where((user) => user != _selectedToUser).toList();
  }

  // 이미 선택된 보내는 사람들 목록
  List<String> get _usedFromUsers {
    return _settlements.map((s) => s.fromUser).toList();
  }

  // 선택 가능한 보내는 사람들 (받는 사람 제외 + 이미 선택된 사람 제외)
  List<String> get _selectableFromUsers {
    if (_selectedToUser == null) return [];
    return _availableFromUsers.where((user) => !_usedFromUsers.contains(user)).toList();
  }

  // 이미 존재하는 정산 쌍인지 확인
  bool _isSettlementExists(String fromUser, String toUser) {
    return _settlements.any((settlement) => 
        settlement.fromUser == fromUser && settlement.toUser == toUser);
  }

  void _addSettlement() {
    if (_selectedFromUser != null && 
        _selectedToUser != null && 
        _amountController.text.isNotEmpty) {
      final amount = int.tryParse(_amountController.text);
      if (amount != null && amount > 0) {
        // 이미 선택된 보내는 사람인지 확인
        if (_usedFromUsers.contains(_selectedFromUser!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('이미 선택된 보내는 사람입니다. 다른 사람을 선택해주세요.'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        setState(() {
          _settlements.add(Settlement(
            fromUser: _selectedFromUser!,
            toUser: _selectedToUser!,
            amount: amount,
          ));
        });
        widget.onUpdateSettlements(_settlements);
        _selectedFromUser = null;
        _amountController.clear();
      }
    }
  }

  void _removeSettlement(int index) {
    setState(() {
      _settlements.removeAt(index);
    });
    widget.onUpdateSettlements(_settlements);
  }

  void _startEditSettlement(int index) {
    setState(() {
      _editingIndex = index;
      _editAmountController.text = _settlements[index].amount.toString();
    });
  }

  void _saveEditSettlement() {
    if (_editingIndex != null && _editAmountController.text.isNotEmpty) {
      final amount = int.tryParse(_editAmountController.text);
      if (amount != null && amount > 0) {
        setState(() {
          _settlements[_editingIndex!] = Settlement(
            fromUser: _settlements[_editingIndex!].fromUser,
            toUser: _settlements[_editingIndex!].toUser,
            amount: amount,
          );
          _editingIndex = null;
          _editAmountController.clear();
        });
        widget.onUpdateSettlements(_settlements);
      }
    }
  }

  void _cancelEditSettlement() {
    setState(() {
      _editingIndex = null;
      _editAmountController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.name),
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
            // 정산 추가 섹션
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '정산 추가',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // 받는 사람 선택 (1명 고정)
                    DropdownButtonFormField<String>(
                      value: _selectedToUser,
                      decoration: InputDecoration(
                        labelText: '받는 사람 (1명 고정)',
                        border: const OutlineInputBorder(),
                        hintText: _settlements.isEmpty 
                            ? '받는 사람을 먼저 선택하세요'
                            : '정산이 추가되어 수정할 수 없습니다',
                      ),
                      items: widget.users.map((user) {
                        return DropdownMenuItem(
                          value: user,
                          child: Text(user),
                        );
                      }).toList(),
                      onChanged: _settlements.isEmpty ? (value) {
                        setState(() {
                          _selectedToUser = value;
                          _selectedFromUser = null; // 보내는 사람 선택 초기화
                        });
                      } : null,
                    ),
                    const SizedBox(height: 16),
                    
                    // 보내는 사람 선택
                    DropdownButtonFormField<String>(
                      value: _selectedFromUser,
                      decoration: InputDecoration(
                        labelText: '보내는 사람',
                        border: const OutlineInputBorder(),
                        hintText: _selectedToUser == null 
                            ? '먼저 받는 사람을 선택하세요' 
                            : _selectableFromUsers.isEmpty
                                ? '모든 보내는 사람이 선택되었습니다'
                                : '보내는 사람을 선택하세요',
                      ),
                      items: _selectableFromUsers.map((user) {
                        return DropdownMenuItem(
                          value: user,
                          child: Text(user),
                        );
                      }).toList(),
                      onChanged: _selectedToUser != null && _selectableFromUsers.isNotEmpty ? (value) {
                        setState(() {
                          _selectedFromUser = value;
                        });
                      } : null,
                    ),
                    const SizedBox(height: 16),
                    
                    // 금액 입력
                    TextField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: '금액',
                        border: OutlineInputBorder(),
                        suffixText: '원',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    
                    // 추가 버튼
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addSettlement,
                        child: const Text('정산 추가'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // 정산 목록
            Row(
              children: [
                Text(
                  '정산 목록',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_selectedToUser != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '받는 사람: $_selectedToUser',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[800],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            
            Expanded(
              child: _settlements.isEmpty
                  ? const Center(
                      child: Text(
                        '아직 정산이 없습니다.\n위에서 정산을 추가해보세요!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _settlements.length,
                      itemBuilder: (context, index) {
                        final settlement = _settlements[index];
                        final isEditing = _editingIndex == index;
                        
                        return Card(
                          child: isEditing
                              ? Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${settlement.fromUser} → ${settlement.toUser}',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: _editAmountController,
                                        decoration: const InputDecoration(
                                          labelText: '금액',
                                          border: OutlineInputBorder(),
                                          suffixText: '원',
                                        ),
                                        keyboardType: TextInputType.number,
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: _cancelEditSettlement,
                                            child: const Text('취소'),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton(
                                            onPressed: _saveEditSettlement,
                                            child: const Text('저장'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )
                              : ListTile(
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
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () => _startEditSettlement(index),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _removeSettlement(index),
                                      ),
                                    ],
                                  ),
                                ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.check),
        label: const Text('완료'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

// 최종 정산 페이지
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
    _finalSettlements = _calculateOptimalSettlements();
  }

  List<FinalSettlement> _calculateOptimalSettlements() {
    List<FinalSettlement> settlements = [];
    
    // 각 유저의 잔액을 복사하여 수정
    Map<String, int> remainingBalances = Map.from(_userBalances);
    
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

// 최종 정산 데이터 모델
class FinalSettlement {
  final String fromUser;
  final String toUser;
  final int amount;

  FinalSettlement({
    required this.fromUser,
    required this.toUser,
    required this.amount,
  });
}

// 정산 상세 내역 데이터 모델
class SettlementDetail {
  final String gameName;
  final String fromUser;
  final String toUser;
  final int amount;

  SettlementDetail({
    required this.gameName,
    required this.fromUser,
    required this.toUser,
    required this.amount,
  });
}
