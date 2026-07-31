import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:institution_account/models/institution_model.dart';

class InstitutionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> createInstitution({
    required String uid,
    required String name,
    required String phone,
    required String email,
  }) async {
    await _firestore.collection('institutions').doc(uid).set({
      'name': name,
      'phone': phone,
      'email': email,
      'logoUrl': '',
      'address': '',
      'description': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<InstitutionModel> getInstitution(String uid) async {
    final doc = await _firestore.collection('institutions').doc(uid).get();

    return InstitutionModel.fromMap(doc.id, doc.data() ?? {});
  }

  Stream<InstitutionModel> watchInstitution(String uid) {
    return _firestore
        .collection('institutions')
        .doc(uid)
        .snapshots()
        .map((doc) => InstitutionModel.fromMap(doc.id, doc.data() ?? {}));
  }

  Future<String> uploadLogo({
    required String uid,
    required Uint8List bytes,
  }) async {
    final ref = _storage.ref().child('institutions/$uid/logo.png');
    final uploadTask = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/png'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> updateInstitution({
    required String uid,
    required InstitutionModel institution,
  }) async {
    await _firestore
        .collection('institutions')
        .doc(uid)
        .set(institution.toMap(), SetOptions(merge: true));
  }
}
