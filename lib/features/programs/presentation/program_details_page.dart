import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/features/programs/presentation/pages/add_program_page.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_dashboard_actions.dart';
import 'package:institution_account/features/programs/providers/current_program_provider.dart';
import 'package:institution_account/features/programs/providers/program_repository_provider.dart';
import 'package:institution_account/features/transactions/presentation/pages/widgets/transaction_list.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_balance_card.dart';

class ProgramDetailsPage extends ConsumerWidget {
  final String programId;

  const ProgramDetailsPage({super.key, required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programAsync = ref.watch(currentProgramProvider(programId));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Program Details"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: programAsync.hasValue
                ? () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            AddProgramPage(program: programAsync.value!),
                      ),
                    );
                  }
                : null,
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );

                if (confirm != true) return;

                try {
                  final uid = FirebaseAuth.instance.currentUser!.uid;

                  await ref
                      .read(programRepositoryProvider)
                      .deleteProgram(institutionId: uid, programId: programId);

                  if (!context.mounted) return;

                  context.pop();
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.red),
                    SizedBox(width: 10),
                    Text("Delete Program"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: programAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (e, _) => Center(child: Text(e.toString())),

        data: (program) {
          return Padding(
            padding: const EdgeInsets.all(20),

            child: ListView(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .04),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              program.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            if (program.description.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  program.description,
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                ProgramBalanceCard(program: program),
                const SizedBox(height: 24),

                ProgramDashboardActions(
                  programId: program.id,
                  programName: program.name,
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    const Text(
                      "Transactions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "Latest",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                TransactionList(programId: program.id),
              ],
            ),
          );
        },
      ),
    );
  }
}
