import "settlement.dart";

class Game {
  final int id;
  final String name;
  List<Settlement> settlements;

  Game({
    required this.id,
    required this.name,
    required this.settlements,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'settlements': settlements.map((settlement) => settlement.toJson()).toList(),
    };
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      settlements: (json['settlements'] as List<dynamic>?)
          ?.map((settlement) => Settlement.fromJson(settlement))
          .toList() ?? [],
    );
  }
}
