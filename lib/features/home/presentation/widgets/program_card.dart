import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/core/widgets/cashflow_split_bar.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/models/program_model.dart';

class ProgramCard extends StatelessWidget {
  final ProgramModel program;
  final VoidCallback? onToggleHome;
  final VoidCallback? onToggleComplete;

  const ProgramCard({
    super.key,
    required this.program,
    this.onToggleHome,
    this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = program.balance >= 0;
    final accentColor = isPositive ? AppColors.primary : AppColors.danger;
    final accentBg = isPositive ? AppColors.primaryLight : AppColors.dangerLight;
    final balanceColor = isPositive ? AppColors.success : AppColors.danger;
    final balanceBg = isPositive ? AppColors.successLight : AppColors.dangerLight;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push('/program/${program.id}'),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    width: 5,
                    color: program.isCompleted
                        ? AppColors.textSecondary
                        : accentColor,
                  ),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMiniCard = constraints.maxWidth < 290;
                  final stackQuickPills = constraints.maxWidth < 340;

                  return Padding(
                          padding: EdgeInsets.fromLTRB(
                            isMiniCard ? 12 : 16,
                            isMiniCard ? 13 : 16,
                            isMiniCard ? 12 : 16,
                            13,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: isMiniCard ? 36 : 42,
                                    height: isMiniCard ? 36 : 42,
                                    decoration: BoxDecoration(
                                      color: program.isCompleted
                                          ? AppColors.surfaceMuted
                                          : accentBg.withValues(alpha: 0.75),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      program.isCompleted
                                          ? Icons.task_alt_rounded
                                          : Icons.account_balance_wallet_rounded,
                                      color: program.isCompleted
                                          ? AppColors.success
                                          : accentColor,
                                      size: isMiniCard ? 19 : 21,
                                    ),
                                  ),
                                  SizedBox(width: isMiniCard ? 10 : 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          program.name,
                                          style: TextStyle(
                                            fontSize: isMiniCard ? 15 : 16.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        if (program.description.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            program.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (!isMiniCard) ...[
                                    const SizedBox(width: 10),
                                    _BalanceBadge(
                                      balance: program.balance,
                                      balanceColor: balanceColor,
                                      balanceBg: balanceBg,
                                    ),
                                  ],
                                ],
                              ),

                              if (isMiniCard) ...[
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "നിലവിലെ ബാലൻസ്",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: balanceBg.withValues(alpha: 0.7),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "₹${program.balance.toStringAsFixed(0)}",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: balanceColor,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],

                              if (program.offer > 0 ||
                                  (onToggleHome != null &&
                                      !program.isCompleted) ||
                                  onToggleComplete != null) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    if (program.offer > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.local_offer_rounded,
                                              size: 13,
                                              color: AppColors.warning,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              "ഓഫർ: ₹${program.offer.toStringAsFixed(0)}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.warning,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (onToggleHome != null &&
                                        !program.isCompleted)
                                      InkWell(
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: onToggleHome,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: program.showOnHome
                                                ? AppColors.primaryLight
                                                : AppColors.surfaceMuted,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: program.showOnHome
                                                  ? AppColors.primary
                                                      .withValues(alpha: 0.4)
                                                  : AppColors.border,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                program.showOnHome
                                                    ? Icons.home_rounded
                                                    : Icons.home_outlined,
                                                size: 14,
                                                color: program.showOnHome
                                                    ? AppColors.primary
                                                    : AppColors.textSecondary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                program.showOnHome
                                                    ? "On Home"
                                                    : "Add to Home",
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: program.showOnHome
                                                      ? AppColors.primary
                                                      : AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    if (onToggleComplete != null)
                                      InkWell(
                                        borderRadius: BorderRadius.circular(10),
                                        onTap: onToggleComplete,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: program.isCompleted
                                                ? AppColors.primaryLight
                                                : AppColors.successLight,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: (program.isCompleted
                                                      ? AppColors.primary
                                                      : AppColors.success)
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                program.isCompleted
                                                    ? Icons.replay_rounded
                                                    : Icons
                                                        .check_circle_outline_rounded,
                                                size: 14,
                                                color: program.isCompleted
                                                    ? AppColors.primary
                                                    : AppColors.success,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                program.isCompleted
                                                    ? "Reopen"
                                                    : "Completed",
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: program.isCompleted
                                                      ? AppColors.primary
                                                      : AppColors.success,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 12),

                              CashflowSplitBar(
                                income: program.income,
                                expense: program.expense,
                                height: 5,
                              ),

                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Expanded(
                                    child: _LedgerMiniMetric(
                                      label: "വരവ്",
                                      amount: program.income,
                                      color: AppColors.success,
                                      icon: Icons.south_west_rounded,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 28,
                                    color: AppColors.divider,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: _LedgerMiniMetric(
                                        label: "ചെലവ്",
                                        amount: program.expense,
                                        color: AppColors.danger,
                                        icon: Icons.north_east_rounded,
                                      ),
                                    ),
                                  ),
                                  if (!program.isCompleted &&
                                      !stackQuickPills) ...[
                                    const SizedBox(width: 6),
                                    _QuickEntryPill(
                                      label: "+ വരവ്",
                                      color: AppColors.success,
                                      background: AppColors.successLight,
                                      onTap: () {
                                        context.push(
                                          '/add-transaction',
                                          extra: {
                                            'programId': program.id,
                                            'programName': program.name,
                                            'type': TransactionType.income,
                                          },
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 6),
                                    _QuickEntryPill(
                                      label: "- ചെലവ്",
                                      color: AppColors.danger,
                                      background: AppColors.dangerLight,
                                      onTap: () {
                                        context.push(
                                          '/add-transaction',
                                          extra: {
                                            'programId': program.id,
                                            'programName': program.name,
                                            'type': TransactionType.expense,
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),

                              if (!program.isCompleted && stackQuickPills) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _QuickEntryPill(
                                        label: "+ വരവ്",
                                        color: AppColors.success,
                                        background: AppColors.successLight,
                                        centered: true,
                                        onTap: () {
                                          context.push(
                                            '/add-transaction',
                                            extra: {
                                              'programId': program.id,
                                              'programName': program.name,
                                              'type': TransactionType.income,
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _QuickEntryPill(
                                        label: "- ചെലവ്",
                                        color: AppColors.danger,
                                        background: AppColors.dangerLight,
                                        centered: true,
                                        onTap: () {
                                          context.push(
                                            '/add-transaction',
                                            extra: {
                                              'programId': program.id,
                                              'programName': program.name,
                                              'type': TransactionType.expense,
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceBadge extends StatelessWidget {
  final double balance;
  final Color balanceColor;
  final Color balanceBg;

  const _BalanceBadge({
    required this.balance,
    required this.balanceColor,
    required this.balanceBg,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          "നിലവിലെ ബാലൻസ്",
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: balanceBg.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            "₹${balance.toStringAsFixed(0)}",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: balanceColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _LedgerMiniMetric extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _LedgerMiniMetric({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  "₹${amount.toStringAsFixed(0)}",
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickEntryPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;
  final bool centered;
  final VoidCallback onTap;

  const _QuickEntryPill({
    required this.label,
    required this.color,
    required this.background,
    this.centered = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        alignment: centered ? Alignment.center : null,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: background.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
