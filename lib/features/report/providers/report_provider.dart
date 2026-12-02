import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/providers/current_user_provider.dart';
import 'report_repository_provider.dart';
import '../../../models/report_model.dart';

final reportProvider =
    StreamProvider.family<List<ReportModel>, ({String programId, int? limit})>((
      ref,
      arg,
    ) {
      final repo = ref.watch(reportRepositoryProvider);
      final user = ref.watch(currentUserProvider);

      if (user == null) {
        return Stream.value([]);
      }

      return repo.getReports(institutionId: user.uid, programId: arg.programId);
    });
