import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/models/program_model.dart';

class ProgramRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addProgram({
    required String institutionId,
    required String name,
    required String description,
  }) async {
    await _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .add({
          'name': name,
          'description': description,
          'income': 0,
          'expense': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> updateProgram({
    required String institutionId,
    required ProgramModel program,
  }) async {
    await _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(program.id)
        .update({
          'name': program.name,
          'description': program.description,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> deleteProgram({
    required String institutionId,
    required String programId,
  }) async {
    final programRef = _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId);

    final transactions = await programRef
        .collection('transactions')
        .limit(1)
        .get();

    if (transactions.docs.isNotEmpty) {
      throw Exception('Cannot delete a program that contains transactions.');
    }

    await programRef.delete();
  }

  Stream<List<ProgramModel>> getPrograms(String institutionId) {
    return _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProgramModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<ProgramModel> getProgram({
    required String institutionId,
    required String programId,
  }) {
    return _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId)
        .snapshots()
        .map((doc) => ProgramModel.fromMap(doc.id, doc.data()!));
  }
}
