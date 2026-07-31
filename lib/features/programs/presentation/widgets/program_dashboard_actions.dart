import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../transactions/models/transaction_type.dart';
import 'dashboard_action_card.dart';

class ProgramDashboardActions extends StatelessWidget {
  final String programId;
  final String programName;

  const ProgramDashboardActions({
    super.key,
    required this.programId,
    required this.programName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: DashboardActionCard(
                icon: Icons.add_circle,
                title: "Income",
                color: Colors.green,
                onTap: () {
                  context.push(
                    '/add-transaction',
                    extra: {
                      'programId': programId,
                      'programName': programName,
                      'type': TransactionType.income,
                    },
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DashboardActionCard(
                icon: Icons.remove_circle,
                title: "Expense",
                color: Colors.red,
                onTap: () {
                  context.push(
                    '/add-transaction',
                    extra: {
                      'programId': programId,
                      'programName': programName,
                      'type': TransactionType.expense,
                    },
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: DashboardActionCard(
                icon: Icons.receipt_long,
                title: "Transactions",
                color: Colors.blue,
                onTap: () {
                  context.push('/transactions/$programId');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DashboardActionCard(
                icon: Icons.picture_as_pdf,
                title: "PDF Report",
                color: Colors.deepPurple,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PDF Export coming soon')),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
