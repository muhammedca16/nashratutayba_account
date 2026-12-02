import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/features/programs/presentation/pages/add_program_page.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_balance_card.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_dashboard_actions.dart';
import 'package:institution_account/features/programs/presentation/widgets/program_switcher_sheet.dart';
import 'package:institution_account/features/programs/providers/current_program_provider.dart';
import 'package:institution_account/features/programs/providers/program_repository_provider.dart';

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
            tooltip: "Switch Program",
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => ProgramSwitcherSheet(
                  currentProgramId: programId,
                ),
              );
            },
          ),
          if (programAsync.hasValue)
            IconButton(
              tooltip: programAsync.value!.isCompleted
                  ? "Reopen Program"
                  : "Mark as Completed",
              icon: Icon(
                programAsync.value!.isCompleted
                    ? Icons.task_alt_rounded
                    : Icons.check_circle_outline_rounded,
                color: programAsync.value!.isCompleted
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
              onPressed: () async {
                final program = programAsync.value!;
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await ref.read(programRepositoryProvider).setCompleted(
                      institutionId: uid,
                      programId: program.id,
                      isCompleted: !program.isCompleted,
                    );
              },
            ),
          if (programAsync.hasValue && !programAsync.value!.isCompleted)
            IconButton(
              tooltip: programAsync.value!.showOnHome
                  ? "Remove from Home"
                  : "Show on Home",
              icon: Icon(
                programAsync.value!.showOnHome
                    ? Icons.home_rounded
                    : Icons.home_outlined,
                color: programAsync.value!.showOnHome
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
              onPressed: () async {
                final program = programAsync.value!;
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await ref.read(programRepositoryProvider).setShowOnHome(
                      institutionId: uid,
                      programId: program.id,
                      showOnHome: !program.showOnHome,
                    );
              },
            ),
          IconButton(
            tooltip: "Edit Program",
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
                    title: const Text("Delete Program"),
                    content: const Text(
                      "Are you sure you want to delete this program and all its records?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          minimumSize: const Size(88, 42),
                        ),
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

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: AppColors.danger),
                    SizedBox(width: 10),
                    Text(
                      "Delete Program",
                      style: TextStyle(color: AppColors.danger),
                    ),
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
          final isPositive = program.balance >= 0;
          final badgeColor = isPositive ? AppColors.success : AppColors.danger;
          final badgeBg =
              isPositive ? AppColors.successLight : AppColors.dangerLight;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: badgeBg.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: badgeColor,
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
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (program.isCompleted) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                "Completed",
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ),
                          ],
                          if (program.description.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                program.description,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ProgramBalanceCard(program: program),
              const SizedBox(height: 22),
              ProgramDashboardActions(
                programId: program.id,
                programName: program.name,
              ),
            ],
          );
        },
      ),
    );
  }
}
