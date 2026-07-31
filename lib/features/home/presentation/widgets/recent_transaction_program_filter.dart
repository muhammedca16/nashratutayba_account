import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/programs/providers/sorted_program_provider.dart';
import '../../providers/recent_transaction_filter_provider.dart';

class RecentTransactionProgramFilter extends ConsumerWidget {
  const RecentTransactionProgramFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(recentTransactionFilterProvider);

    final programsAsync = ref.watch(sortedProgramsProvider);

    return programsAsync.when(
      loading: () => const SizedBox(),

      error: (_, __) => const SizedBox(),

      data: (programs) {
        return DropdownButtonFormField<String?>(
          value: filter.programId,

          decoration: const InputDecoration(labelText: "Program"),

          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text("All Programs"),
            ),

            ...programs.map(
              (program) => DropdownMenuItem<String?>(
                value: program.id,
                child: Text(program.name),
              ),
            ),
          ],

          onChanged: (value) {
            ref
                .read(recentTransactionFilterProvider.notifier)
                .setProgram(value);
          },
        );
      },
    );
  }
}
