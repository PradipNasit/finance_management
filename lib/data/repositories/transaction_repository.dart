import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/transaction_model.dart';

class TransactionRepository {
  final SupabaseClient _client;

  TransactionRepository(this._client);

  Future<List<TransactionModel>> fetchTransactions({
    required String userId,
    required String accountId,
  }) async {
    final rows = await _client
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .eq('account_id', accountId)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addTransaction({
    required String userId,
    required String accountId,
    required TransactionType type,
    required String title,
    required double amount,
    String? note,
  }) async {
    await _client.from('transactions').insert({
      'user_id': userId,
      'account_id': accountId,
      'type': type == TransactionType.checkIn ? 'check_in' : 'check_out',
      'title': title,
      'amount': amount,
      'note': note,
    });
  }

  Future<void> deleteTransaction({required String transactionId}) async {
    await _client.from('transactions').delete().eq('id', transactionId);
  }
}

