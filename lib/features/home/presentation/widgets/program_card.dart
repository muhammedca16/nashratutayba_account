import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/models/program_model.dart';

class ProgramCard extends StatelessWidget {
  final ProgramModel program;

  const ProgramCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: () {
        context.push('/program/${program.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Allows the card to wrap content height
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start, // Aligns icon properly if text wraps
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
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
                        // Removed maxLines and overflow to let it wrap fully
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      if (program.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            program.description,
                            // Removed maxLines and overflow to let it wrap fully
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: Colors.grey,
                ),
              ],
            ),

            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "നിലവിലെ ബാലൻസ്",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (program.offer > 0) ...[
                  const SizedBox(width: 20),
                  const Text(
                    "ഓഫർ",
                    style: TextStyle(fontSize: 13,
                    color: Color.fromARGB(255, 103, 102, 102),
                    fontWeight: FontWeight.w500,),
                  ),
                ]
              ],
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "₹ ${program.balance.toStringAsFixed(0)}",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -.5,
                  ),
                ),
                if (program.offer > 0) ...[
                  const SizedBox(width: 20),
                  Text(
                    "₹ ${program.offer.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ]
              ],
            ),

            const SizedBox(height: 24), // Replaced Spacer() with a fixed spacing

            Row(
              children: [
                Expanded(
                  child: _AmountCard(
                    title: "വരവ്",
                    value: program.income,
                    color: Colors.green,
                    icon: Icons.south_rounded,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _AmountCard(
                    title: "ചെലവ്",
                    value: program.expense,
                    color: Colors.red,
                    icon: Icons.north_rounded,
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
  final double value;
  final Color color;
  final IconData icon;

  const _AmountCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: .15),
            child: Icon(icon, size: 16, color: color),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),

                const SizedBox(height: 2),

                Text(
                  "₹${value.toStringAsFixed(0)}",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}