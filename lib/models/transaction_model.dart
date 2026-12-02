import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';

class TransactionModel {
  final String id;
  final double amount;
  final String reason;

  /// Actual date of the transaction
  final DateTime transactionDate;

  /// Name of the operator who added the transaction
  final String addedByName;

  /// Program information
  final String programId;
  final String programName;

  final TransactionType type;
  final String institutionId;

  /// Optional legacy download URL or Firestore receipt flag
  final String receiptUrl;
  final bool hasReceipt;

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
    this.receiptUrl = '',
    this.hasReceipt = false,
  });

  bool get hasBill => hasReceipt || receiptUrl.isNotEmpty;

  factory TransactionModel.fromMap(String id, Map<String, dynamic> map) {
    final url = map['receiptUrl'] ?? '';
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
              : TransactionType.offer,
      institutionId: map['institutionId'] ?? '',
      receiptUrl: url,
      hasReceipt: map['hasReceipt'] == true || url.isNotEmpty,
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
      'receiptUrl': receiptUrl,
      'hasReceipt': hasReceipt,
    };
  }
}
