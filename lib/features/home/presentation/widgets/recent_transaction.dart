import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transactions/recent_transaction_tile.dart';

import '../../../transactions/providers/recent_transactions_provider.dart';

class RecentTransactions extends ConsumerWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(allTransactionsProvider);

    return transactions.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      ),

      error: (e, _) =>
          Padding(padding: const EdgeInsets.all(20), child: Text(e.toString())),

      data: (list) {
        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text("No transactions found")),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final transaction = list[index];
            return RecentTransactionTile(transaction: transaction);
          },
        );
      },
    );
  }
}

