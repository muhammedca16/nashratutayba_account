import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transactions/recent_transaction_tile.dart';
import 'package:institution_account/features/home/providers/filtered_transactions_provider.dart';

class RecentTransactionList extends ConsumerWidget {
  const RecentTransactionList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(filteredTransactionsProvider);

    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text("No transactions found"),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return RecentTransactionTile(transaction: transactions[index]);
      },
    );
  }
}
