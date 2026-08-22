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
                title: "വരവ്",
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
                title: "ചെലവ്",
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
            const SizedBox(width: 12),
            Expanded(
              child: DashboardActionCard(
                icon: Icons.local_offer,
                title: "ഓഫർ",
                color: Colors.orange,
                onTap: () {
                  context.push(
                    '/add-transaction',
                    extra: {
                      'programId': programId,
                      'programName': programName,
                      'type': TransactionType.offer,
                    },
                  );
                },
              ),
            ),
            
          ],
        ),
        const SizedBox(width: 12),
        Row(
          children: [
            Expanded(
              child: DashboardActionCard(
                icon: Icons.history_outlined,
                title: "ഇടപാടുകൾ",
                color: Colors.blue,
                onTap: () {
                  context.push('/transactions/$programId');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DashboardActionCard(
                icon: Icons.receipt_long,
                title: "റിപ്പോർട്ട്",
                color: Colors.blue,
                onTap: () {
                  context.push(
                    '/report',
                    extra: {
                      'programId': programId,
                      'programName': programName,
                    },
                  );
                },
              ),
            ),

          ]
        ),

        const SizedBox(height: 12),

      ],
    );
  }
}
