import "game.dart";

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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date,
      'users': users,
      'games': games.map((game) => game.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SettlementInfo.fromJson(Map<String, dynamic> json) {
    return SettlementInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      date: json['date'] ?? '',
      users: List<String>.from(json['users'] ?? []),
      games: (json['games'] as List<dynamic>?)
          ?.map((game) => Game.fromJson(game))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
