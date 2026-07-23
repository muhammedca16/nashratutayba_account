import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/institution/providers/institution_repository_provider.dart';

import '../../../models/institution_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

final institutionProvider =
    FutureProvider<InstitutionModel>((ref) async {

  final uid = FirebaseAuth.instance.currentUser!.uid;

  final repo =
      ref.read(institutionRepositoryProvider);

  return repo.getInstitution(uid);
});