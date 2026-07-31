import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';

import '../../../../models/transaction_model.dart';

class TransactionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _collection(
    String institutionId,
    String programId,
  ) {
    return _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId)
        .collection('transactions');
  }

  // ===========================
  // ADD / RESTORE TRANSACTION
  // ===========================

  Future<void> addTransaction({
    required String institutionId,
    required String programId,
    required TransactionModel transaction,
  }) async {
    final programRef = _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId);

    await _firestore.runTransaction((trx) async {
      final snapshot = await trx.get(programRef);

      final data = snapshot.data() ?? {};

      double income = (data['income'] ?? 0).toDouble();
      double expense = (data['expense'] ?? 0).toDouble();

      final transactionRef = transaction.id.isNotEmpty
          ? programRef.collection('transactions').doc(transaction.id)
          : programRef.collection('transactions').doc();

      trx.set(transactionRef, transaction.toMap());

      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
      }

      trx.update(programRef, {
        'income': income,
        'expense': expense,
        'balance': income - expense,
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // ===========================
  // LIVE TRANSACTIONS
  // ===========================

  Stream<List<TransactionModel>> getTransactions({
    required String institutionId,
    required String programId,
  }) {
    return _collection(institutionId, programId)
        .orderBy('transactionDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // ===========================
  // UPDATE TRANSACTION
  // ===========================

  Future<void> updateTransaction({
    required String institutionId,
    required String programId,
    required TransactionModel oldTransaction,
    required TransactionModel newTransaction,
  }) async {
    final programRef = _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId);

    final transactionRef = programRef
        .collection('transactions')
        .doc(oldTransaction.id);

    await _firestore.runTransaction((trx) async {
      final snapshot = await trx.get(programRef);

      final data = snapshot.data()!;

      double income = (data['income'] ?? 0).toDouble();
      double expense = (data['expense'] ?? 0).toDouble();

      // Remove old transaction
      if (oldTransaction.type == TransactionType.income) {
        income -= oldTransaction.amount;
      } else {
        expense -= oldTransaction.amount;
      }

      // Add new transaction
      if (newTransaction.type == TransactionType.income) {
        income += newTransaction.amount;
      } else {
        expense += newTransaction.amount;
      }

      trx.update(programRef, {
        'income': income,
        'expense': expense,
        'balance': income - expense,
        'updatedAt': Timestamp.now(),
      });

      trx.update(transactionRef, newTransaction.toMap());
    });
  }

  // ===========================
  // DELETE TRANSACTION
  // ===========================

  Future<void> deleteTransaction({
    required String institutionId,
    required String programId,
    required TransactionModel transaction,
  }) async {
    final programRef = _firestore
        .collection('institutions')
        .doc(institutionId)
        .collection('programs')
        .doc(programId);

    final transactionRef = programRef
        .collection('transactions')
        .doc(transaction.id);

    await _firestore.runTransaction((trx) async {
      final snapshot = await trx.get(programRef);

      final data = snapshot.data()!;

      double income = (data['income'] ?? 0).toDouble();
      double expense = (data['expense'] ?? 0).toDouble();

      if (transaction.type == TransactionType.income) {
        income -= transaction.amount;
      } else {
        expense -= transaction.amount;
      }

      trx.update(programRef, {
        'income': income,
        'expense': expense,
        'balance': income - expense,
        'updatedAt': Timestamp.now(),
      });

      trx.delete(transactionRef);
    });
  }

  Stream<List<TransactionModel>> getRecentTransactions({
    required String institutionId,
    int limit = 5,
  }) {
    return _firestore
        .collectionGroup('transactions')
        .where('institutionId', isEqualTo: institutionId)
        .orderBy('transactionDate', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<TransactionModel>> getAllTransactions({
    required String institutionId,
  }) {
    return _firestore
        .collectionGroup('transactions')
        .where('institutionId', isEqualTo: institutionId)
        .orderBy('transactionDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
