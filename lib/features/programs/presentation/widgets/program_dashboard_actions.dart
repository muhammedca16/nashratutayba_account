import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../transactions/models/transaction_type.dart';
import 'dashboard_action_card.dart';

class ProgramDashboardActions extends StatelessWidget {
  final String programId;

  const ProgramDashboardActions({
    super.key,
    required this.programId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            DashboardActionCard(
              icon: Icons.add_circle,
              title: "Income",
              color: Colors.green,
              onTap: () {
                context.push(
                  '/add-transaction',
                  extra: {
                    'programId': programId,
                    'type': TransactionType.income,
                  },
                );
              },
            ),

            const SizedBox(width: 12),

            DashboardActionCard(
              icon: Icons.remove_circle,
              title: "Expense",
              color: Colors.red,
              onTap: () {
                context.push(
                  '/add-transaction',
                  extra: {
                    'programId': programId,
                    'type': TransactionType.expense,
                  },
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            DashboardActionCard(
              icon: Icons.receipt_long,
              title: "Transactions",
              color: Colors.blue,
              onTap: () {
    context.push('/transactions/$programId');
    },
            ),

            const SizedBox(width: 12),

            DashboardActionCard(
              icon: Icons.people,
              title: "Members",
              color: Colors.orange,
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }
}