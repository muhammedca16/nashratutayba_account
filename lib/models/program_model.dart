import 'package:cloud_firestore/cloud_firestore.dart';

class ProgramModel {
  final String id;
  final String name;
  final String description;

  final double income;
  final double expense;
  final double offer;
  final bool showOnHome;
  final bool isCompleted;

  final DateTime createdAt;
  final DateTime updatedAt;

  const ProgramModel({
    required this.id,
    required this.name,
    required this.description,
    required this.income,
    required this.expense,
    required this.offer,
    this.showOnHome = false,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  double get balance => income - expense;

  factory ProgramModel.fromMap(String id, Map<String, dynamic> map) {
    return ProgramModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      income: (map['income'] ?? 0).toDouble(),
      expense: (map['expense'] ?? 0).toDouble(),
      offer: (map['offer'] ?? 0).toDouble(),
      showOnHome: map['showOnHome'] == true,
      isCompleted: map['isCompleted'] == true,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'income': income,
      'expense': expense,
      'showOnHome': showOnHome,
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'offer': offer,
    };
  }
}
