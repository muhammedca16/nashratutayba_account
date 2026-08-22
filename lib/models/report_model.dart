import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String programId;
  final String programName;
  final String description;
  final DateTime? createdAt;

  ReportModel({
    required this.id,
    required this.programId,
    required this.programName,
    required this.description,
    this.createdAt,
  });

  factory ReportModel.fromMap(String id, Map<String, dynamic>? map) {
    if (map == null) {
      return ReportModel(id: id, programId: '', programName: '', description: '', createdAt: DateTime.now());
    }

    DateTime? parsedDate;
    if (map['createdAt'] != null) {
      if (map['createdAt'] is Timestamp) {
        parsedDate = (map['createdAt'] as Timestamp).toDate();
      }
    }

    return ReportModel(
      id: id,
      programId: map['programId']?.toString() ?? '',
      programName: map['programName']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      createdAt: parsedDate ?? DateTime.now(),
    );
  }
}