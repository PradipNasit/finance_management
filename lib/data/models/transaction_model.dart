enum TransactionType { checkIn, checkOut }

class TransactionModel {
  final String id;
  final String accountId;
  final String userId;
  final TransactionType type;
  final String title;
  final double amount;
  final String? note;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.accountId,
    required this.userId,
    required this.type,
    required this.title,
    required this.amount,
    this.note,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final typeString = json['type'] as String;
    return TransactionModel(
      id: json['id'] as String,
      accountId: json['account_id'] as String,
      userId: json['user_id'] as String,
      type: typeString == 'check_in' ? TransactionType.checkIn : TransactionType.checkOut,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'account_id': accountId,
        'user_id': userId,
        'type': type == TransactionType.checkIn ? 'check_in' : 'check_out',
        'title': title,
        'amount': amount,
        'note': note,
      };
}

