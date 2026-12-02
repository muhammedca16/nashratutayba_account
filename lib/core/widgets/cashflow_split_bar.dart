import 'package:flutter/material.dart';

import '../../app/app_colors.dart';

/// Displays a sleek dual-color horizontal ledger bar comparing Income (green)
/// and Expense (red) proportions.
class CashflowSplitBar extends StatelessWidget {
  final double income;
  final double expense;
  final double height;
  final Color? trackColor;

  const CashflowSplitBar({
    super.key,
    required this.income,
    required this.expense,
    this.height = 6,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final safeIncome = income < 0 ? 0.0 : income;
    final safeExpense = expense < 0 ? 0.0 : expense;
    final total = safeIncome + safeExpense;

    if (total <= 0) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: trackColor ?? AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(height),
        ),
      );
    }

    final incomeFlex = ((safeIncome / total) * 1000).round().clamp(1, 999);
    final expenseFlex = (1000 - incomeFlex).clamp(1, 999);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            if (safeIncome > 0)
              Expanded(
                flex: incomeFlex,
                child: Container(color: const Color(0xFF16A34A)),
              ),
            if (safeIncome > 0 && safeExpense > 0)
              Container(width: 2, color: Colors.white.withValues(alpha: 0.45)),
            if (safeExpense > 0)
              Expanded(
                flex: expenseFlex,
                child: Container(color: const Color(0xFFEF4444)),
              ),
          ],
        ),
      ),
    );
  }
}

