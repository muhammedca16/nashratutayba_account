import 'package:flutter/material.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transaction_date_filter.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transaction_program_filter.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transaction_sort_filter.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transaction_type_filter.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transactions/recent_transaction_list.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transactions/recent_transaction_search_bar.dart';
import 'package:institution_account/models/recent_transaction_filter.dart';

class RecentTransactionsPage extends StatelessWidget {
  const RecentTransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recent Transactions")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
  SizedBox(height: 10),

  RecentTransactionSearchBar(),

  SizedBox(height: 16),

  Row(
    children: [
      Expanded(
        child: RecentTransactionProgramFilter(),
      ),
      SizedBox(width: 12),
      Expanded(
        child: RecentTransactionDateFilter(),
      ),
    ],
  ),

  SizedBox(height: 16),

  Row(
    children: [
      Expanded(
        child: RecentTransactionTypeFilter(),
      ),
      SizedBox(width: 12),
      RecentTransactionSortFilter(), // icon only
    ],
  ),

  SizedBox(height: 20),

  RecentTransactionList(),
],
      ),
    );
  }
}
