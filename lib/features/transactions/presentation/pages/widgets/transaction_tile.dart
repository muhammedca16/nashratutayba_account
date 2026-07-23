import 'package:flutter/material.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/models/transaction_model.dart';
import 'package:intl/intl.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome =
        transaction.type == TransactionType.income;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isIncome ? Colors.green : Colors.red,
          child: Icon(
            isIncome
                ? Icons.arrow_downward
                : Icons.arrow_upward,
            color: Colors.white,
          ),
        ),

        title: Text(
  "₹ ${transaction.amount.toStringAsFixed(2)}",
  style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 18,
    color:
        isIncome
            ? Colors.green
            : Colors.red,
  ),
),

        subtitle: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(transaction.reason),

    const SizedBox(height: 4),

    Text(
      DateFormat(
        'dd MMM yyyy • hh:mm a',
      ).format(transaction.dateTime),
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
    ),
  ],
),

        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit?.call();
            } else if (value == 'delete') {
              onDelete?.call();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}