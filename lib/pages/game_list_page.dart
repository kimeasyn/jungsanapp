import 'package:flutter/material.dart';
import '../models/game.dart';
import '../models/settlement_info.dart';
import 'game_settlement_page.dart';
import 'final_settlement_page.dart';
import 'settlement_list_page.dart';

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
