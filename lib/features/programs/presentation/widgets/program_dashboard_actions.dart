import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Actions",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DashboardActionCard(
                icon: Icons.south_west_rounded,
                title: "വരവ്",
                color: AppColors.success,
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
                icon: Icons.north_east_rounded,
                title: "ചെലവ്",
                color: AppColors.danger,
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
                icon: Icons.local_offer_outlined,
                title: "ഓഫർ",
                color: AppColors.warning,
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
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DashboardActionCard(
                icon: Icons.history_rounded,
                title: "ഇടപാടുകൾ",
                color: AppColors.primary,
                onTap: () {
                  context.push('/transactions/$programId');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DashboardActionCard(
                icon: Icons.receipt_long_rounded,
                title: "റിപ്പോർട്ട്",
                color: AppColors.accentRed,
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
          ],
        ),
      ],
    );
  }
}
