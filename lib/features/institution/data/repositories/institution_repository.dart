import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/models/institution_model.dart';

class InstitutionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  Future<InstitutionModel> getInstitution(String uid) async {
    final doc = await _firestore
        .collection('institutions')
        .doc(uid)
        .get();

    return InstitutionModel.fromMap(
      doc.id,
      doc.data()!,
    );
  }
}