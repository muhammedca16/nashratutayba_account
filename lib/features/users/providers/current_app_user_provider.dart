import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import '../../authentication/providers/current_user_provider.dart';
import 'user_repository_provider.dart';

final currentAppUserProvider = StreamProvider<UserModel>((ref) {
  final authUser = ref.watch(currentUserProvider);

  if (authUser == null) {
    return const Stream.empty();
  }

  return ref
      .watch(userRepositoryProvider)
      .watchUser(institutionId: authUser.uid, userId: authUser.uid);
});
