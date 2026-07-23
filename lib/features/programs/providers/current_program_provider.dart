import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/authentication/providers/current_user_provider.dart';

import '../../../models/program_model.dart';
import 'program_repository_provider.dart';

final currentProgramProvider =
    StreamProvider.family<ProgramModel, String>((ref, programId) {
  final uid = ref.read(currentUserProvider)!.uid;

  final repo = ref.read(programRepositoryProvider);

  return repo.getProgram(
    institutionId: uid,
    programId: programId,
  );
});