import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/recent_transaction_filter_provider.dart';

class RecentTransactionSearchBar extends ConsumerWidget {
  const RecentTransactionSearchBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      onChanged: (value) {
        ref.read(recentTransactionFilterProvider.notifier).setSearch(value);
      },
      decoration: InputDecoration(
        hintText: "Search by reason, program...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
