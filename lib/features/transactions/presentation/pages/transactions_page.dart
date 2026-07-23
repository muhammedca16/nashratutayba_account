import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/programs/providers/current_program_provider.dart';
import 'package:institution_account/features/transactions/models/date_filter.dart';
import 'package:institution_account/features/transactions/models/transaction_filter.dart';
import 'package:institution_account/features/transactions/presentation/pages/widgets/transaction_list.dart';
import 'package:institution_account/features/transactions/providers/date_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_filter_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_search_provider.dart';

class TransactionsPage extends ConsumerWidget {
  final String programId;

  const TransactionsPage({
    super.key,
    required this.programId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programAsync =
    ref.watch(currentProgramProvider(programId));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            programAsync.when(
  loading: () =>
      const CircularProgressIndicator(),

  error: (e, _) =>
      Text(e.toString()),

  data: (program) {

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Income",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  "₹ ${program.income.toStringAsFixed(2)}",
                ),

              ],
            ),

            const Divider(),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Expense",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  "₹ ${program.expense.toStringAsFixed(2)}",
                ),

              ],
            ),

            const Divider(),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Balance",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  "₹ ${program.balance.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

              ],
            ),

          ],
        ),
      ),
    );
  },
),
const SizedBox(height: 12),

Consumer(
  builder: (context, ref, _) {
    final filter =
        ref.watch(transactionFilterProvider);

    return Wrap(
      spacing: 8,
      children: [

        ChoiceChip(
          label: const Text("All"),
          selected:
              filter ==
              TransactionFilter.all,
          onSelected: (_) {
            ref
                .read(
                  transactionFilterProvider.notifier,
                )
                .state =
                TransactionFilter.all;
          },
        ),

        ChoiceChip(
          label: const Text("Income"),
          selected:
              filter ==
              TransactionFilter.income,
          onSelected: (_) {
            ref
                .read(
                  transactionFilterProvider.notifier,
                )
                .state =
                TransactionFilter.income;
          },
        ),

        ChoiceChip(
          label: const Text("Expense"),
          selected:
              filter ==
              TransactionFilter.expense,
          onSelected: (_) {
            ref
                .read(
                  transactionFilterProvider.notifier,
                )
                .state =
                TransactionFilter.expense;
          },
        ),
      ],
    );
  },
),

const SizedBox(height: 12),

Consumer(
  builder: (context, ref, _) {

    final dateFilter =
        ref.watch(dateFilterProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,

      child: Row(
        children: [

          ChoiceChip(
            label: const Text("All"),
            selected:
                dateFilter ==
                DateFilter.all,
            onSelected: (_) {
              ref
                  .read(
                    dateFilterProvider.notifier,
                  )
                  .state = DateFilter.all;
            },
          ),

          const SizedBox(width: 8),

          ChoiceChip(
            label: const Text("Today"),
            selected:
                dateFilter ==
                DateFilter.today,
            onSelected: (_) {
              ref
                  .read(
                    dateFilterProvider.notifier,
                  )
                  .state = DateFilter.today;
            },
          ),

          const SizedBox(width: 8),

          ChoiceChip(
            label: const Text("Week"),
            selected:
                dateFilter ==
                DateFilter.week,
            onSelected: (_) {
              ref
                  .read(
                    dateFilterProvider.notifier,
                  )
                  .state = DateFilter.week;
            },
          ),

          const SizedBox(width: 8),

          ChoiceChip(
            label: const Text("Month"),
            selected:
                dateFilter ==
                DateFilter.month,
            onSelected: (_) {
              ref
                  .read(
                    dateFilterProvider.notifier,
                  )
                  .state = DateFilter.month;
            },
          ),

          const SizedBox(width: 8),

          ChoiceChip(
            label: const Text("Year"),
            selected:
                dateFilter ==
                DateFilter.year,
            onSelected: (_) {
              ref
                  .read(
                    dateFilterProvider.notifier,
                  )
                  .state = DateFilter.year;
            },
          ),

        ],
      ),
    );
  },
),

            const SizedBox(height: 16),

            TextField(
  decoration: InputDecoration(
    hintText: "Search...",
    prefixIcon: const Icon(Icons.search),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  onChanged: (value) {
    ref.read(transactionSearchProvider.notifier).state =
        value.toLowerCase();
  },
),

            const SizedBox(height: 16),

            Expanded(
              child: TransactionList(
                programId: programId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}