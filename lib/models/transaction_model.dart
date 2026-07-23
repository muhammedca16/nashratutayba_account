import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';


class TransactionModel {
  final String id;
  final double amount;
  final String reason;
  final DateTime dateTime;
  final String addedBy;
  final TransactionType type;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.reason,
    required this.dateTime,
    required this.addedBy,
    required this.type,
  });

  factory TransactionModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return TransactionModel(
      id: id,
      amount: (map['amount'] as num).toDouble(),
      reason: map['reason'] ?? '',
      dateTime: (map['dateTime'] as Timestamp).toDate(),
      addedBy: map['addedBy'] ?? '',
      type: map['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'reason': reason,
      'dateTime': Timestamp.fromDate(dateTime),
      'addedBy': addedBy,
      'type': type.name,
    };
  }
}