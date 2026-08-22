import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'report_repository_provider.dart';
import '../../../models/report_model.dart';

final reportProvider = StreamProvider.family<List<ReportModel>, ({String programId, int? limit})>((ref, arg) {
  final repo = ref.watch(reportRepositoryProvider);
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return Stream.value([]);
  }

  return repo.getReports(
    institutionId: user.uid,
    programId: arg.programId,
  );
});