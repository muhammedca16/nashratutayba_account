import 'package:flutter/material.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/widgets/cashflow_split_bar.dart';
import '../../../../models/program_model.dart';

class ProgramBalanceCard extends StatelessWidget {
  final ProgramModel program;

  const ProgramBalanceCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final isPositive = program.balance >= 0;
    final balanceColor = isPositive
        ? const Color(0xFF4ADE80)
        : const Color(0xFFF87171);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: AppColors.ledgerGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: balanceColor,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "നിലവിലെ ബാലൻസ്",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "₹ ${program.balance.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: isPositive ? Colors.white : const Color(0xFFFCA5A5),
                letterSpacing: -0.6,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),

          if (program.offer > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_offer_rounded,
                    size: 14,
                    color: Color(0xFFFCD34D),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "ഓഫർ: ₹ ${program.offer.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFDE68A),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),

          CashflowSplitBar(
            income: program.income,
            expense: program.expense,
            height: 7,
            trackColor: Colors.white.withValues(alpha: 0.16),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _AmountCard(
                  title: "വരവ്",
                  subtitle: "Income",
                  amount: program.income,
                  color: const Color(0xFF4ADE80),
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AmountCard(
                  title: "ചെലവ്",
                  subtitle: "Expense",
                  amount: program.expense,
                  color: const Color(0xFFF87171),
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double amount;
  final Color color;
  final IconData icon;

  const _AmountCard({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            "$title · $subtitle",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "₹ ${amount.toStringAsFixed(2)}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
