import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/features/transactions/models/date_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/features/transactions/providers/date_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_repository_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_search_provider.dart';
import 'package:institution_account/models/transaction_model.dart';
import 'package:intl/intl.dart';
import '../receipt_viewer_page.dart';
import 'transaction_tile.dart';

class TransactionList extends ConsumerWidget {
  final String programId;
  final int? limit; // Limit the number of transactions displayed

  const TransactionList({super.key, required this.programId, this.limit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = ref.watch(transactionSearchProvider);
    final filter = ref.watch(transactionFilterProvider);
    final transactions = ref.watch(transactionProvider((programId: programId, limit: limit)));
    final dateFilter = ref.watch(dateFilterProvider);

    return transactions.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (list) {
        final filtered = list.where((transaction) {
          final matchesSearch =
              transaction.reason.toLowerCase().contains(search.toLowerCase()) ||
              transaction.amount.toString().contains(search);

          final matchesFilter =
              filter == TransactionFilter.all ||
              (filter == TransactionFilter.income &&
                  transaction.type == TransactionType.income) ||
              (filter == TransactionFilter.expense &&
                  transaction.type == TransactionType.expense) ||
              (filter == TransactionFilter.offer &&
                  transaction.type == TransactionType.offer);

          final now = DateTime.now();
          bool matchesDate = true;

          switch (dateFilter) {
            case DateFilter.today:
              matchesDate =
                  transaction.transactionDate.year == now.year &&
                  transaction.transactionDate.month == now.month &&
                  transaction.transactionDate.day == now.day;
              break;

            case DateFilter.week:
              matchesDate =
                  now.difference(transaction.transactionDate).inDays <= 7;
              break;

            case DateFilter.month:
              matchesDate =
                  transaction.transactionDate.year == now.year &&
                  transaction.transactionDate.month == now.month;
              break;

            case DateFilter.year:
              matchesDate = transaction.transactionDate.year == now.year;
              break;

            case DateFilter.all:
              matchesDate = true;
              break;
          }

          return matchesSearch && matchesFilter && matchesDate;
        }).toList();

        if (filtered.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 60,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 14),
                const Text(
                  "No Transactions Found",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  "Try changing the search or filters.",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 10),
          itemCount: filtered.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final transaction = filtered[index];

            return TransactionTile(
              transaction: transaction,
              onViewReceipt: transaction.hasBill
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          fullscreenDialog: true,
                          builder: (_) => ReceiptViewerPage(
                            imageUrl: transaction.receiptUrl.isNotEmpty
                                ? transaction.receiptUrl
                                : null,
                            institutionId: transaction.institutionId,
                            programId: transaction.programId,
                            transactionId: transaction.id,
                            title: transaction.reason.isEmpty
                                ? 'Bill / Receipt'
                                : transaction.reason,
                            subtitle:
                                '₹${transaction.amount.toStringAsFixed(0)} • ${DateFormat("dd MMM yyyy").format(transaction.transactionDate)}',
                          ),
                        ),
                      );
                    }
                  : null,
              onEdit: () {
                context.push(
                  '/add-transaction',
                  extra: {
                    'programId': programId,
                    'programName': transaction.programName,
                    'type': transaction.type,
                    'transaction': transaction,
                  },
                );
              },
              onDelete: () {
                _showDeleteDialog(context, ref, programId, transaction);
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
  String programId,
  TransactionModel transaction,
) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Delete Transaction"),
        content: const Text(
          "Are you sure you want to delete this transaction?",
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(88, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text("Delete"),
          ),
        ],
      );
    },
  );

  if (confirm == true) {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await ref
          .read(transactionRepositoryProvider)
          .deleteTransaction(
            institutionId: uid,
            programId: programId,
            transaction: transaction,
          );

      if (!context.mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();

      messenger.showSnackBar(
        SnackBar(
          content: const Text("Transaction deleted"),
          duration: const Duration(seconds: 3),
          persist: false,
          action: SnackBarAction(
            label: "UNDO",
            onPressed: () async {
              messenger.hideCurrentSnackBar();
              try {
                await ref
                    .read(transactionRepositoryProvider)
                    .addTransaction(
                      institutionId: uid,
                      programId: programId,
                      transaction: transaction,
                    );
              } catch (e) {
                if (!context.mounted) return;

                messenger.clearSnackBars();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(e.toString()),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
