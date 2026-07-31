import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import 'user_repository_provider.dart';

final usersProvider = StreamProvider<List<UserModel>>((ref) {
  final authUser = FirebaseAuth.instance.currentUser;

  if (authUser == null) {
    return Stream.value([]);
  }

  return ref
      .watch(userRepositoryProvider)
      .getUsers(institutionId: authUser.uid);
});
