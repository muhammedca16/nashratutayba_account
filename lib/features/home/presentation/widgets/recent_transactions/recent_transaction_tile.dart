import 'package:flutter/material.dart';
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/models/transaction_model.dart';
import 'package:intl/intl.dart';

class RecentTransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  const RecentTransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final income = transaction.type == TransactionType.income;
    final offer = transaction.type == TransactionType.offer;

    final color = income ? AppColors.success : (offer ? AppColors.warning : AppColors.danger);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              income ? Icons.south_rounded : (offer ? Icons.local_offer : Icons.north_rounded),
              color: color,
              size: 22,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaction.reason.isEmpty
                            ? (income ? "Income" : (offer ? "Offer" : "Expense"))
                            : transaction.reason,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      "₹${transaction.amount.toStringAsFixed(0)}",
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    
                  ],
                ),

                const SizedBox(height: 6),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _InfoChip(
                      icon: Icons.folder_outlined,
                      text: transaction.programName,
                    ),
                    _InfoChip(
                      icon: Icons.person_outline_rounded,
                      text: transaction.addedByName,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  DateFormat(
                    "dd MMM yyyy • hh:mm a",
                  ).format(transaction.transactionDate),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.grey.shade700),

          const SizedBox(width: 4),

          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
