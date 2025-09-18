import 'package:flutter/material.dart';
import '../models/settlement.dart';
import '../models/game.dart';
import 'settlement_list_page.dart';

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
        onPressed: () {
          // 정산 데이터를 상위 페이지로 전달
          widget.onUpdateSettlements(_settlements);
          Navigator.pop(context);
        },
        icon: const Icon(Icons.check),
        label: const Text('완료'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
