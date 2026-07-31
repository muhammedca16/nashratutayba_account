import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import 'user_repository_provider.dart';

final currentAppUserProvider = StreamProvider<UserModel>((ref) {
  final authUser = FirebaseAuth.instance.currentUser;

  if (authUser == null) {
    throw Exception('User not logged in');
  }

  return ref
      .watch(userRepositoryProvider)
      .watchUser(institutionId: authUser.uid, userId: authUser.uid);
});
