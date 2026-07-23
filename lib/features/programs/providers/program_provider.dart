import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/program_model.dart';
import 'program_repository_provider.dart';

final programProvider =
    StreamProvider<List<ProgramModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  final repo = ref.read(programRepositoryProvider);

  return repo.getPrograms(uid);
});