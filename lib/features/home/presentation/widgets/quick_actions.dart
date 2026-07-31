import 'package:flutter/material.dart';

import 'quick_action_card.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback onProgramsTap;

  const QuickActions({super.key, required this.onProgramsTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),

      child: Column(
        children: [
          Row(
            children: [
              QuickActionCard(
                icon: Icons.add_circle,
                title: "Income",
                color: Colors.green,
                onTap: () {},
              ),

              const SizedBox(width: 16),

              QuickActionCard(
                icon: Icons.remove_circle,
                title: "Expense",
                color: Colors.red,
                onTap: () {},
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              QuickActionCard(
                icon: Icons.folder_copy,
                title: "Programs",
                color: Colors.blue,
                onTap: onProgramsTap,
              ),

              const SizedBox(width: 16),

              QuickActionCard(
                icon: Icons.people,
                title: "Users",
                color: Colors.orange,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
