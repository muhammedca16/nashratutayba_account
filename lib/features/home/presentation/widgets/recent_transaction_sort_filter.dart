import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/home/providers/recent_transaction_sort_provider.dart';
import 'package:institution_account/models/recent_transaction_sort.dart';

class RecentTransactionSortFilter extends ConsumerWidget {
  const RecentTransactionSortFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sort = ref.watch(recentTransactionSortProvider);

    return PopupMenuButton<RecentTransactionSort>(
      initialValue: sort,
      tooltip: "Sort",
      onSelected: (value) {
        ref.read(recentTransactionSortProvider.notifier).state = value;
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: RecentTransactionSort.newest,
          child: Text("Newest First"),
        ),
        PopupMenuItem(
          value: RecentTransactionSort.oldest,
          child: Text("Oldest First"),
        ),
        PopupMenuItem(
          value: RecentTransactionSort.highestAmount,
          child: Text("Highest Amount"),
        ),
        PopupMenuItem(
          value: RecentTransactionSort.lowestAmount,
          child: Text("Lowest Amount"),
        ),
      ],
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Icon(Icons.sort),
      ),
    );
  }
}