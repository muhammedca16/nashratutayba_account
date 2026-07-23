import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/transaction_model.dart';
import 'transaction_repository_provider.dart';

final transactionProvider =
    StreamProvider.family<List<TransactionModel>, String>(
  (ref, programId) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return ref
        .read(transactionRepositoryProvider)
        .getTransactions(
          institutionId: uid,
          programId: programId,
        );
  },
);