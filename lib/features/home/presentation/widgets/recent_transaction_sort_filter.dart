import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/home/providers/recent_transaction_filter_provider.dart';
import 'package:institution_account/models/recent_transaction_sort.dart';

class RecentTransactionSortFilter extends ConsumerWidget {
  const RecentTransactionSortFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read the current sort state directly from the filter object
    final currentSort = ref.watch(recentTransactionFilterProvider).sort;

    return PopupMenuButton<RecentTransactionSort>(
      initialValue: currentSort,
      tooltip: "Sort",
      onSelected: (value) {
        // Update the filter provider state using copyWith
        ref.read(recentTransactionFilterProvider.notifier).state =
            ref.read(recentTransactionFilterProvider).copyWith(sort: value);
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