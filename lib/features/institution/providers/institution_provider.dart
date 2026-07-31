import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/institution/providers/institution_repository_provider.dart';

import '../../../models/institution_model.dart';

final institutionProvider = StreamProvider<InstitutionModel>((ref) {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final repo = ref.read(institutionRepositoryProvider);

  return repo.watchInstitution(uid);
});
