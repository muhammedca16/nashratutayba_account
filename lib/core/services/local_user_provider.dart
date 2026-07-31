import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'local_user_service.dart';

final localUserServiceProvider = Provider((ref) => LocalUserService());

final localUserProvider = FutureProvider<String?>((ref) async {
  return ref.read(localUserServiceProvider).getName();
});
