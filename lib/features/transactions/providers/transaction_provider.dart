import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:institution_account/features/authentication/providers/current_user_provider.dart';
import 'package:institution_account/features/transactions/providers/transaction_repository_provider.dart';
import 'package:institution_account/models/transaction_model.dart';

final transactionProvider =
    StreamProvider.family<
      List<TransactionModel>,
      ({String programId, int? limit})
    >((ref, args) {
      final user = ref.watch(currentUserProvider);
      if (user == null) {
        return Stream.value([]);
      }

      return ref
          .watch(transactionRepositoryProvider)
          .getTransactions(
            institutionId: user.uid,
            programId: args.programId,
            limit: args.limit,
          );
    });
