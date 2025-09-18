class Settlement {
  final String fromUser;
  final String toUser;
  final int amount;

  Settlement({
    required this.fromUser,
    required this.toUser,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'fromUser': fromUser,
      'toUser': toUser,
      'amount': amount,
    };
  }

  factory Settlement.fromJson(Map<String, dynamic> json) {
    return Settlement(
      fromUser: json['fromUser'] ?? '',
      toUser: json['toUser'] ?? '',
      amount: json['amount'] ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Settlement &&
        other.fromUser == fromUser &&
        other.toUser == toUser &&
        other.amount == amount;
  }

  @override
  int get hashCode {
    return fromUser.hashCode ^ toUser.hashCode ^ amount.hashCode;
  }
}
