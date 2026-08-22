import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';

class TransactionModel {
  final String id;
  final double amount;
  final String reason;

  /// Actual date of the transaction
  final DateTime transactionDate;

  /// UID of the user who added the transaction
  final String addedByName;

  /// Program information (used for Home Recent Transactions)
  final String programId;
  final String programName;

  final TransactionType type;
  final String institutionId;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.reason,
    required this.transactionDate,
    required this.addedByName,
    required this.programId,
    required this.programName,
    required this.type,
    required this.institutionId,
  });

  factory TransactionModel.fromMap(String id, Map<String, dynamic> map) {
    return TransactionModel(
      id: id,
      amount: (map['amount'] as num).toDouble(),
      reason: map['reason'] ?? '',
      transactionDate: (map['transactionDate'] as Timestamp).toDate(),
      addedByName: map['addedByName'] ?? '',
      programId: map['programId'] ?? '',
      programName: map['programName'] ?? '',
      type: map['type'] == 'income'
          ? TransactionType.income
          : map['type'] == 'expense'
              ? TransactionType.expense
              : TransactionType.offer
          ,
      institutionId: map['institutionId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'reason': reason,
      'transactionDate': Timestamp.fromDate(transactionDate),
      'addedByName': addedByName,
      'programId': programId,
      'programName': programName,
      'type': type.name,
      'institutionId': institutionId,
    };
  }
}
