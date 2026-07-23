import 'package:flutter/material.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/models/transaction_model.dart';

class RecentTransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  const RecentTransactionTile({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome =
        transaction.type == TransactionType.income;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            isIncome
                ? Colors.green.shade100
                : Colors.red.shade100,
        child: Icon(
          isIncome
              ? Icons.arrow_downward
              : Icons.arrow_upward,
          color:
              isIncome
                  ? Colors.green
                  : Colors.red,
        ),
      ),

      title: Text(
        transaction.reason,
      ),

      subtitle: Text(
        transaction.addedBy,
      ),

      trailing: Text(
        "${isIncome ? '+' : '-'} ₹${transaction.amount}",
        style: TextStyle(
          color:
              isIncome
                  ? Colors.green
                  : Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}