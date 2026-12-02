import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/models/program_model.dart';

class ProgramRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _programsRef(String institutionId) {
    return _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs');
  }

  Future<void> addProgram({
    required String institutionId,
    required String name,
    required String description,
    bool showOnHome = true,
    bool isCompleted = false,
  }) async {
    await _programsRef(institutionId).add({
      'name': name,
      'description': description,
      'income': 0,
      'expense': 0,
      'showOnHome': showOnHome,
      'isCompleted': isCompleted,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProgram({
    required String institutionId,
    required ProgramModel program,
  }) async {
    await _programsRef(institutionId).doc(program.id).update({
      'name': program.name,
      'description': program.description,
      'showOnHome': program.showOnHome,
      'isCompleted': program.isCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setShowOnHome({
    required String institutionId,
    required String programId,
    required bool showOnHome,
  }) async {
    await _programsRef(institutionId).doc(programId).update({
      'showOnHome': showOnHome,
    });
  }

  Future<void> setCompleted({
    required String institutionId,
    required String programId,
    required bool isCompleted,
  }) async {
    await _programsRef(institutionId).doc(programId).update({
      'isCompleted': isCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateHomeProgramsSelection({
    required String institutionId,
    required Map<String, bool> changes,
  }) async {
    if (changes.isEmpty) return;

    final batch = _firestore.batch();
    final ref = _programsRef(institutionId);

    for (final entry in changes.entries) {
      batch.update(ref.doc(entry.key), {'showOnHome': entry.value});
    }

    await batch.commit();
  }

  Future<void> deleteProgram({
    required String institutionId,
    required String programId,
  }) async {
    final programRef = _programsRef(institutionId).doc(programId);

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
    return _programsRef(institutionId)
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
    return _programsRef(institutionId)
        .doc(programId)
        .snapshots()
        .map((doc) => ProgramModel.fromMap(doc.id, doc.data()!));
  }
}
