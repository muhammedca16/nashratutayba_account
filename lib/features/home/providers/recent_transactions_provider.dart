import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/transactions/providers/recent_transactions_provider.dart';
import '../../../models/transaction_model.dart';

final recentTransactionsProvider = Provider<List<TransactionModel>>((ref) {
  final transactionsAsync = ref.watch(allTransactionsProvider);

  return transactionsAsync.when(
    data: (transactions) => transactions,
    loading: () => [],
    error: (_, __) => [],
  );
});
