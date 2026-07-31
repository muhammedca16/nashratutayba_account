import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:institution_account/features/institution/providers/institution_repository_provider.dart';
import 'package:institution_account/features/users/providers/user_repository_provider.dart';

import 'auth_provider.dart';

final authControllerProvider = StateNotifierProvider<AuthController, bool>((
  ref,
) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<bool> {
  final Ref ref;

  AuthController(this.ref) : super(false);

  bool get isLoading => state;

  Future<void> signIn({required String email, required String password}) async {
    state = true;

    try {
      final repo = ref.read(authRepositoryProvider);

      await repo.signIn(email: email, password: password);
    } finally {
      state = false;
    }
  }

  Future<void> signUp({
    required String institutionName,
    required String phone,
    required String email,
    required String password,
  }) async {
    state = true;

    try {
      final authRepo = ref.read(authRepositoryProvider);

      final credential = await authRepo.signUp(
        email: email,
        password: password,
      );

      final institutionRepo = ref.read(institutionRepositoryProvider);

      await institutionRepo.createInstitution(
        uid: credential.user!.uid,
        name: institutionName,
        phone: phone,
        email: email,
      );
      final userRepo = ref.read(userRepositoryProvider);

      await userRepo.createInitialAdmin(
        institutionId: credential.user!.uid,
        uid: credential.user!.uid,
        name: institutionName,
        email: email,
        phone: phone,
      );
    } finally {
      state = false;
    }
  }

  Future<void> signOut() async {
    final repo = ref.read(authRepositoryProvider);

    await repo.signOut();
  }
}
