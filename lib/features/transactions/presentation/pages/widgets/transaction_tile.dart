import 'package:flutter/material.dart';
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/models/transaction_model.dart';
import 'package:intl/intl.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onViewReceipt;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onViewReceipt,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final isOffer = transaction.type == TransactionType.offer;
    final hasReceipt = transaction.hasBill;

    final color = isIncome
        ? AppColors.success
        : (isOffer ? AppColors.warning : AppColors.danger);
    final bgColor = isIncome
        ? AppColors.successLight
        : (isOffer ? AppColors.warningLight : AppColors.dangerLight);
    final prefix = isIncome ? "+" : (isOffer ? "" : "-");

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: hasReceipt ? onViewReceipt : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: color),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: bgColor.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isIncome
                                  ? Icons.south_west_rounded
                                  : (isOffer
                                      ? Icons.local_offer_outlined
                                      : Icons.north_east_rounded),
                              color: color,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        transaction.reason.isEmpty
                                            ? (isIncome
                                                ? "Income"
                                                : (isOffer
                                                    ? "Offer"
                                                    : "Expense"))
                                            : transaction.reason,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      flex: 0,
                                      child: Text(
                                        "$prefix₹${transaction.amount.toStringAsFixed(0)}",
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 28,
                                      ),
                                      icon: const Icon(
                                        Icons.more_vert_rounded,
                                        size: 19,
                                        color: AppColors.textSecondary,
                                      ),
                                      onSelected: (value) {
                                        if (value == 'receipt') {
                                          onViewReceipt?.call();
                                        } else if (value == 'edit') {
                                          onEdit?.call();
                                        } else {
                                          onDelete?.call();
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        if (hasReceipt)
                                          const PopupMenuItem(
                                            value: 'receipt',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.receipt_long_rounded,
                                                  size: 18,
                                                  color: AppColors.primary,
                                                ),
                                                SizedBox(width: 10),
                                                Text("View Bill / Receipt"),
                                              ],
                                            ),
                                          ),
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit_rounded, size: 18),
                                              SizedBox(width: 10),
                                              Text("Edit"),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_rounded,
                                                color: AppColors.danger,
                                                size: 18,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                "Delete",
                                                style: TextStyle(
                                                  color: AppColors.danger,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _Chip(
                                      icon: Icons.person_outline,
                                      text: transaction.addedByName,
                                    ),
                                    if (hasReceipt)
                                      InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: onViewReceipt,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryLight,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.receipt_long_rounded,
                                                size: 12.5,
                                                color: AppColors.primary,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                "View Bill",
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    Text(
                                      DateFormat(
                                        "dd MMM yyyy • hh:mm a",
                                      ).format(transaction.transactionDate),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Chip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
