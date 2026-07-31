import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/models/recent_transaction_filter.dart';
import '../../providers/recent_transaction_filter_provider.dart';

class RecentTransactionDateFilter extends ConsumerWidget {
  const RecentTransactionDateFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(recentTransactionFilterProvider);

    return DropdownButtonFormField<RecentTransactionDate>(
      value: filter.date,

      decoration: const InputDecoration(labelText: "Date"),

      items: const [
        DropdownMenuItem(
          value: RecentTransactionDate.all,
          child: Text("All Time"),
        ),
        DropdownMenuItem(
          value: RecentTransactionDate.today,
          child: Text("Today"),
        ),
        DropdownMenuItem(
          value: RecentTransactionDate.week,
          child: Text("Last 7 Days"),
        ),
        DropdownMenuItem(
          value: RecentTransactionDate.month,
          child: Text("This Month"),
        ),
      ],

      onChanged: (value) {
        if (value == null) return;

        ref.read(recentTransactionFilterProvider.notifier).setDate(value);
      },
    );
  }
}
