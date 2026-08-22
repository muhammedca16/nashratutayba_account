import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/transactions/providers/transaction_repository_provider.dart';
import 'package:institution_account/models/transaction_model.dart';

final transactionProvider =
    StreamProvider.family<
      List<TransactionModel>,
      ({String programId, int? limit})
    >((ref, args) {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      // Use args.programId and args.limit
      return ref
          .read(transactionRepositoryProvider)
          .getTransactions(
            institutionId: uid,
            programId: args.programId,
            limit: args.limit,
          );
    });
