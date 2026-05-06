import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/account_model.dart';

class AccountRepository {
  final SupabaseClient _client;

  AccountRepository(this._client);

  Future<List<AccountModel>> fetchAccounts({required String userId}) async {
    final rows = await _client
        .from('accounts')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addAccount({required String userId, required String name}) async {
    await _client.from('accounts').insert({'user_id': userId, 'name': name});
  }

  Future<void> deleteAccount({required String accountId}) async {
    await _client.from('accounts').delete().eq('id', accountId);
  }

  Future<Map<String, double>> fetchAccountBalances({required String userId}) async {
    final rows = await _client
        .from('transactions')
        .select('account_id,type,amount')
        .eq('user_id', userId);

    final balances = <String, double>{};
    for (final row in (rows as List<dynamic>)) {
      final data = row as Map<String, dynamic>;
      final accountId = data['account_id'] as String;
      final type = data['type'] as String;
      final amount = (data['amount'] as num).toDouble();

      final signedAmount = type == 'check_in' ? amount : -amount;
      balances[accountId] = (balances[accountId] ?? 0) + signedAmount;
    }

    return balances;
  }
}

