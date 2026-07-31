import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_model.dart';
import 'user_provider.dart';

final userByUidProvider = Provider.family<UserModel?, String>((ref, uid) {
  final users = ref.watch(usersProvider);

  return users.when(
    data: (list) {
      try {
        return list.firstWhere((user) => user.uid == uid);
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
