import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../programs/models/program_sort.dart';
import '../../../programs/providers/program_sort_provider.dart';

class ProgramSortButton extends ConsumerWidget {
  const ProgramSortButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sort = ref.watch(programSortProvider);

    String label;

    switch (sort) {
      case ProgramSort.updated:
        label = "Recent";
        break;

      case ProgramSort.newest:
        label = "Newest";
        break;

      case ProgramSort.oldest:
        label = "Oldest";
        break;
    }

    return PopupMenuButton<ProgramSort>(
      initialValue: sort,
      tooltip: "Sort Programs",
      offset: const Offset(0, 45),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.swap_vert_rounded,
              size: 18,
              color: Colors.black87,
            ),

            const SizedBox(width: 6),

            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),

            const SizedBox(width: 2),

            const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
