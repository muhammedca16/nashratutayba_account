import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/models/recent_transaction_filter.dart';

import '../../providers/recent_transaction_filter_provider.dart';

class RecentTransactionTypeFilter extends ConsumerWidget {
  const RecentTransactionTypeFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(recentTransactionFilterProvider);

    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text("All"),
          selected: filter.type == RecentTransactionType.all,
          onSelected: (_) {
            ref
                .read(recentTransactionFilterProvider.notifier)
                .setType(RecentTransactionType.all);
          },
        ),

        ChoiceChip(
          label: const Text("Income"),
          selected: filter.type == RecentTransactionType.income,
          onSelected: (_) {
            ref
                .read(recentTransactionFilterProvider.notifier)
                .setType(RecentTransactionType.income);
          },
        ),

        ChoiceChip(
          label: const Text("Expense"),
          selected: filter.type == RecentTransactionType.expense,
          onSelected: (_) {
            ref
                .read(recentTransactionFilterProvider.notifier)
                .setType(RecentTransactionType.expense);
          },
        ),
        ChoiceChip(
          label: const Text("Offer"),
          selected: filter.type == RecentTransactionType.offer,
          onSelected: (_) {
            ref
                .read(recentTransactionFilterProvider.notifier)
                .setType(RecentTransactionType.offer);
          },
        ),
      ],
    );
  }
}
