import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_dashboard_actions.dart';
import 'package:institution_account/features/programs/providers/current_program_provider.dart';
import 'package:institution_account/features/transactions/presentation/pages/widgets/transaction_list.dart';

class ProgramDetailsPage extends ConsumerWidget {
  final String programId;

  const ProgramDetailsPage({
    super.key,
    required this.programId,
  });

  @override
Widget build(BuildContext context, WidgetRef ref) {

  final programAsync =
      ref.watch(currentProgramProvider(programId));

  return Scaffold(
    appBar: AppBar(),

    body: programAsync.when(

      loading: () =>
          const Center(
            child: CircularProgressIndicator(),
          ),

      error: (e, _) =>
          Center(
            child: Text(e.toString()),
          ),

      data: (program) {

        return Padding(
          padding: const EdgeInsets.all(20),

          child: ListView(
            children: [

              Text(
                program.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                program.description,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              Card(
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        const Text(
          "Balance",
          style: TextStyle(
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          "₹ ${program.balance.toStringAsFixed(2)}",
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                const Text("Income"),
                Text("₹ ${program.income}"),
              ],
            ),
            Column(
              children: [
                const Text("Expense"),
                Text("₹ ${program.expense}"),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
),
              const SizedBox(height: 24),

ProgramDashboardActions(
  programId: program.id,
),
const SizedBox(height: 30),

const Text(
  "Recent Transactions",
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 16),

TransactionList(
  programId: program.id,
),

            ],
          ),
        );

      },

    ),
  );
}
}