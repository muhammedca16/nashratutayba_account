import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).value ??
      FirebaseAuth.instance.currentUser;
});
