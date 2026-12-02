import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/authentication/providers/current_user_provider.dart';
import 'package:institution_account/features/institution/providers/institution_repository_provider.dart';

import '../../../models/institution_model.dart';

final institutionProvider = StreamProvider<InstitutionModel>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const Stream.empty();
  }
  final repo = ref.watch(institutionRepositoryProvider);
  return repo.watchInstitution(user.uid);
});
