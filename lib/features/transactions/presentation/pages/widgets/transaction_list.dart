import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/transactions/models/date_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/features/transactions/presentation/pages/add_transaction_page.dart';
import 'package:institution_account/features/transactions/providers/date_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_search_provider.dart';
import 'package:institution_account/models/transaction_model.dart';
import 'transaction_tile.dart';

class TransactionList extends ConsumerWidget {
  final String programId;

  const TransactionList({
    super.key,
    required this.programId,
  });
  

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search =
    ref.watch(transactionSearchProvider);

final filter =
    ref.watch(transactionFilterProvider);
    final transactions =
        ref.watch(transactionProvider(programId));
        final dateFilter =
    ref.watch(dateFilterProvider);
    

    return transactions.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      error: (e, _) => Center(
        child: Text(e.toString()),
      ),

      data: (list) {

  final filtered =
      list.where((transaction) {

    final matchesSearch =
        transaction.reason
                .toLowerCase()
                .contains(search) ||

            transaction.amount
                .toString()
                .contains(search);

    final matchesFilter =
        filter ==
                TransactionFilter.all ||

            (filter ==
                    TransactionFilter.income &&
                transaction.type ==
                    TransactionType.income) ||

            (filter ==
                    TransactionFilter.expense &&
                transaction.type ==
                    TransactionType.expense);
                    final now = DateTime.now();

bool matchesDate = true;

switch (dateFilter) {

  case DateFilter.today:

    matchesDate =
        transaction.dateTime.year ==
            now.year &&
        transaction.dateTime.month ==
            now.month &&
        transaction.dateTime.day ==
            now.day;

    break;

  case DateFilter.week:

    matchesDate =
        now.difference(
          transaction.dateTime,
        ).inDays <=
        7;

    break;

  case DateFilter.month:

    matchesDate =
        transaction.dateTime.year ==
            now.year &&
        transaction.dateTime.month ==
            now.month;

    break;

  case DateFilter.year:

    matchesDate =
        transaction.dateTime.year ==
        now.year;

    break;

  case DateFilter.all:

    matchesDate = true;

    break;
}

    return matchesSearch &&
       matchesFilter &&
       matchesDate;

  }).toList();

  
        if (filtered.isEmpty) {
          return const Center(
  child: Padding(
    padding: EdgeInsets.all(30),
    child: Text(
      "No matching transactions",
      style: TextStyle(fontSize: 16),
    ),
  ),
);
        }
        

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final transaction = filtered[index];

            return TransactionTile(
  transaction: transaction,

  onEdit: () {

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddTransactionPage(
        programId: programId,
        type: transaction.type,
        transaction: transaction,
      ),
    ),
  );

},

  onDelete: () {

    _showDeleteDialog(
      context,
      ref,
      transaction,
    );

  },
);
          },
        );
      },
    );
  }
}
Future<void> _showDeleteDialog(
  BuildContext context,
  WidgetRef ref,
  TransactionModel transaction,
) async {

  final confirm = await showDialog<bool>(
    context: context,

    builder: (context) {

      return AlertDialog(

        title: const Text(
          "Delete Transaction?",
        ),

        content: const Text(
          "Are you sure you want to delete this transaction?",
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },

            child: const Text(
              "Cancel",
            ),
          ),


          ElevatedButton(

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),

            onPressed: () {
              Navigator.pop(context, true);
            },

            child: const Text(
              "Delete",
            ),

          ),

        ],
      );
    },
  );


  if(confirm == true){

    // Delete function will come here

  }

}