import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/authentication/providers/current_user_provider.dart';

import '../../../../models/program_model.dart';
import 'program_repository_provider.dart';

final programProvider = StreamProvider<List<ProgramModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream.value([]);
  }

  final repo = ref.watch(programRepositoryProvider);
  return repo.getPrograms(user.uid);
});
