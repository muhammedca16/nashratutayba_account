import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/features/transactions/providers/all_transactions_provider.dart';
import 'package:institution_account/models/recent_transaction_filter.dart';
import 'package:institution_account/models/recent_transaction_sort.dart';

import '../../../models/transaction_model.dart';
import 'recent_transaction_filter_provider.dart';

final filteredTransactionsProvider =
    Provider<List<TransactionModel>>((ref) {
  final transactionsAsync =
      ref.watch(allTransactionsProvider);

  final filter =
      ref.watch(recentTransactionFilterProvider);
  return transactionsAsync.when(
    loading: () => [],

    error: (_, __) => [],

    data: (transactions) {
      var result = List<TransactionModel>.from(transactions);

      if (filter.search.trim().isNotEmpty) {
        final query =
            filter.search.toLowerCase().trim();

        result = result.where((transaction) {
          return transaction.reason
                  .toLowerCase()
                  .contains(query) ||
              transaction.programName
                  .toLowerCase()
                  .contains(query);
        }).toList();
      }
      // Type filter
      // Program filter
if (filter.programId != null) {
  result = result.where((transaction) {
    return transaction.programId == filter.programId;
  }).toList();
}
if (filter.type != RecentTransactionType.all) {
  result = result.where((transaction) {
    switch (filter.type) {
      case RecentTransactionType.income:
        return transaction.type == TransactionType.income;

      case RecentTransactionType.expense:
        return transaction.type == TransactionType.expense;

      case RecentTransactionType.offer:
        return transaction.type == TransactionType.offer;

      case RecentTransactionType.all:
        return true;
    }
  }).toList();
}

// Date filter

final now = DateTime.now();

switch (filter.date) {
  case RecentTransactionDate.all:
    break;

  case RecentTransactionDate.today:
    result = result.where((transaction) {
      final date = transaction.transactionDate;

      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList();
    break;

  case RecentTransactionDate.week:
    final weekAgo = now.subtract(
      const Duration(days: 7),
    );

    result = result.where((transaction) {
      return transaction.transactionDate.isAfter(weekAgo);
    }).toList();
    break;

  case RecentTransactionDate.month:
    result = result.where((transaction) {
      final date = transaction.transactionDate;

      return date.year == now.year &&
          date.month == now.month;
    }).toList();
    break;
}

switch (filter.sort)
 {
  case RecentTransactionSort.newest:
    result.sort(
      (a, b) => b.transactionDate.compareTo(a.transactionDate),
    );
    break;

  case RecentTransactionSort.oldest:
    result.sort(
      (a, b) => a.transactionDate.compareTo(b.transactionDate),
    );
    break;

  case RecentTransactionSort.highestAmount:
    result.sort(
      (a, b) => b.amount.compareTo(a.amount),
    );
    break;

  case RecentTransactionSort.lowestAmount:
    result.sort(
      (a, b) => a.amount.compareTo(b.amount),
    );
    break;
}

return result;
    },
  );
});