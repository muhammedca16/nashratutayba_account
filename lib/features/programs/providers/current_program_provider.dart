import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/authentication/providers/current_user_provider.dart';

import '../../../models/program_model.dart';
import 'program_repository_provider.dart';

final currentProgramProvider = StreamProvider.family<ProgramModel, String>((
  ref,
  programId,
) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const Stream.empty();
  }

  final repo = ref.watch(programRepositoryProvider);
  return repo.getProgram(institutionId: user.uid, programId: programId);
});
