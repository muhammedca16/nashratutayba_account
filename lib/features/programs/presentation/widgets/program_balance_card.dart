import 'package:flutter/material.dart';
import '../../../../../models/program_model.dart';

class ProgramBalanceCard extends StatelessWidget {
  final ProgramModel program;

  const ProgramBalanceCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final balanceColor = program.balance >= 0 ? Colors.green : Colors.red;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "നിലവിലെ ബാലൻസ്",
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),

            const SizedBox(height: 12),

            Text(
              "₹ ${program.balance.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: balanceColor,
              ),
            ),
            const SizedBox(height: 12),

            if (program.offer > 0) ...[
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center, // Aligned to center
                children: [
                  const Text(
                    "ഓഫർ",
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "₹ ${program.offer.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12), // Optional spacing if it shows up
            ],

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _AmountCard(
                    title: "വരവ്",
                    amount: program.income,
                    color: Colors.green,
                    icon: Icons.arrow_downward,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _AmountCard(
                    title: "ചെലവ്",
                    amount: program.expense,
                    color: Colors.red,
                    icon: Icons.arrow_upward,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;

  const _AmountCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),

          const SizedBox(height: 8),

          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 6),

          Text(
            "₹ ${amount.toStringAsFixed(2)}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
