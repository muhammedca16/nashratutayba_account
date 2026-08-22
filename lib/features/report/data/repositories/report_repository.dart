import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/models/report_model.dart';

class ReportRepository {
  final FirebaseFirestore _firestore;

  ReportRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _collection(String institutionId, String programId) {
    return _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId)
        .collection('reports');
  }

  Future<void> addReport({
    required String institutionId,
    required String programId,
    required String description,
    String? programName,
  }) async {
    await _collection(institutionId, programId).add({
      'programId': programId,
      'programName': programName ?? '',
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateReport({
    required String institutionId,
    required String programId,
    required String reportId,
    required String description,
  }) async {
    await _collection(institutionId, programId).doc(reportId).update({
      'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ReportModel>> getReports({
    required String institutionId,
    required String programId,
  }) {
    return _collection(institutionId, programId).snapshots().map((snapshot) {
      final reports = snapshot.docs.map((doc) {
        return ReportModel.fromMap(doc.id, doc.data());
      }).toList();

      reports.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.now();
        final bDate = b.createdAt ?? DateTime.now();
        return bDate.compareTo(aDate);
      });

      return reports;
    });
  }

  Future<void> deleteReport({
    required String institutionId,
    required String programId,
    required String reportId,
  }) async {
    await _collection(institutionId, programId).doc(reportId).delete();
  }
}