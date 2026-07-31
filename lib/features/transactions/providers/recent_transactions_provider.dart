import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/transaction_model.dart';
import 'transaction_repository_provider.dart';

final allTransactionsProvider = StreamProvider<List<TransactionModel>>((ref) {
  final institutionId = FirebaseAuth.instance.currentUser!.uid;

  return ref
      .read(transactionRepositoryProvider)
      .getRecentTransactions(institutionId: institutionId);
});
