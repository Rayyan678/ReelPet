import 'package:intl/intl.dart';

enum TransactionType {
  earned,
  spent;

  String get displayName => this == TransactionType.earned ? 'Earned' : 'Spent';
}

class CoinTransaction {
  final String id;
  final int amount;
  final String reason;
  final TransactionType type;
  final int timestamp; // epoch ms

  const CoinTransaction({
    required this.id,
    required this.amount,
    required this.reason,
    required this.type,
    required this.timestamp,
  });

  String get formattedDate {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('MMM d, h:mm a').format(date);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'reason': reason,
      'type': type == TransactionType.earned ? 'EARNED' : 'SPENT',
      'timestamp': timestamp,
    };
  }

  factory CoinTransaction.fromMap(Map<String, dynamic> map) {
    final typeStr = map['type']?.toString().toUpperCase() ?? 'EARNED';
    return CoinTransaction(
      id: map['id']?.toString() ?? '',
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      reason: map['reason']?.toString() ?? '',
      type: typeStr == 'SPENT' ? TransactionType.spent : TransactionType.earned,
      timestamp: (map['timestamp'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
