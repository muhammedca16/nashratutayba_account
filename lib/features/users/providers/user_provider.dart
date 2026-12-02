import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../../authentication/providers/current_user_provider.dart';
import 'user_repository_provider.dart';

final usersProvider = StreamProvider<List<UserModel>>((ref) {
  final authUser = ref.watch(currentUserProvider);

  if (authUser == null) {
    return Stream.value([]);
  }

  return ref
      .watch(userRepositoryProvider)
      .getUsers(institutionId: authUser.uid);
});
