import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/program_model.dart';
import '../models/program_sort.dart';
import 'program_provider.dart';
import 'program_sort_provider.dart';

final sortedProgramsProvider = Provider<AsyncValue<List<ProgramModel>>>((ref) {
  final programsAsync = ref.watch(programProvider);
  final sort = ref.watch(programSortProvider);

  return programsAsync.whenData((programs) {
    final list = List<ProgramModel>.from(programs);

    switch (sort) {
      case ProgramSort.updated:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;

      case ProgramSort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;

      case ProgramSort.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }

    return list;
  });
});
