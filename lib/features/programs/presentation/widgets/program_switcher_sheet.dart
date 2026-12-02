import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../../models/program_model.dart';
import '../../providers/sorted_program_provider.dart';

class ProgramSwitcherSheet extends ConsumerStatefulWidget {
  final String currentProgramId;
  final bool openTransactions;

  const ProgramSwitcherSheet({
    super.key,
    required this.currentProgramId,
    this.openTransactions = false,
  });

  @override
  ConsumerState<ProgramSwitcherSheet> createState() =>
      _ProgramSwitcherSheetState();
}

class _ProgramSwitcherSheetState extends ConsumerState<ProgramSwitcherSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectProgram(ProgramModel program) {
    Navigator.pop(context);
    if (program.id == widget.currentProgramId) return;

    if (widget.openTransactions) {
      context.pushReplacement('/transactions/${program.id}');
    } else {
      context.pushReplacement('/program/${program.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final programsAsync = ref.watch(sortedProgramsProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Switch Program Ledger",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) =>
                      setState(() => _query = val.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: "Search program...",
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: programsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(e.toString()),
                  ),
                  data: (programs) {
                    final filtered = _query.isEmpty
                        ? programs
                        : programs
                            .where(
                              (p) => p.name.toLowerCase().contains(_query),
                            )
                            .toList();

                    if (filtered.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          "No programs found",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final program = filtered[index];
                        final isCurrent =
                            program.id == widget.currentProgramId;
                        final isPositive = program.balance >= 0;

                        return Material(
                          color: isCurrent
                              ? AppColors.primaryLight.withValues(alpha: 0.45)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _selectProgram(program),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isCurrent
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet_outlined,
                                    size: 20,
                                    color: isCurrent
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      program.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "₹${program.balance.toStringAsFixed(0)}",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isPositive
                                          ? AppColors.success
                                          : AppColors.danger,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

