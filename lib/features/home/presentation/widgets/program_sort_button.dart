import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_colors.dart';
import '../../../programs/models/program_sort.dart';
import '../../../programs/providers/program_sort_provider.dart';

class ProgramSortButton extends ConsumerWidget {
  const ProgramSortButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sort = ref.watch(programSortProvider);

    final String label = switch (sort) {
      ProgramSort.updated => "Recent",
      ProgramSort.newest => "Newest",
      ProgramSort.oldest => "Oldest",
    };

    return PopupMenuButton<ProgramSort>(
      initialValue: sort,
      tooltip: "Sort Programs",
      offset: const Offset(0, 42),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        ref.read(programSortProvider.notifier).state = value;
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: ProgramSort.updated, child: Text("Last Updated")),
        PopupMenuItem(value: ProgramSort.newest, child: Text("Newest")),
        PopupMenuItem(value: ProgramSort.oldest, child: Text("Oldest")),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.swap_vert_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
