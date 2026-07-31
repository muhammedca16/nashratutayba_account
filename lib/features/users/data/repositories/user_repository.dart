import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../models/user_model.dart';
import '../../models/user_role.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(String institutionId) {
    return _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('users');
  }

  /// Create the first admin user when an institution signs up.
  Future<void> createInitialAdmin({
    required String institutionId,
    required String uid,
    required String name,
    required String email,
    required String phone,
  }) async {
    final user = UserModel(
      id: uid,
      uid: uid,
      name: name,
      email: email,
      phone: phone,
      role: UserRole.admin,
      isActive: true,
      createdAt: DateTime.now(),
    );

    await _collection(institutionId).doc(uid).set(user.toMap());
  }

  Future<void> addUser({
    required String institutionId,
    required UserModel user,
  }) async {
    await _collection(institutionId).doc(user.uid).set(user.toMap());
  }

  Future<void> updateUser({
    required String institutionId,
    required UserModel user,
  }) async {
    await _collection(institutionId).doc(user.uid).update(user.toMap());
  }

  Future<void> deleteUser({
    required String institutionId,
    required String userId,
  }) async {
    await _collection(institutionId).doc(userId).delete();
  }

  Stream<List<UserModel>> getUsers({required String institutionId}) {
    return _collection(institutionId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<UserModel> watchUser({
    required String institutionId,
    required String userId,
  }) {
    return _collection(institutionId)
        .doc(userId)
        .snapshots()
        .map((doc) => UserModel.fromMap(doc.id, doc.data() ?? {}));
  }
}
