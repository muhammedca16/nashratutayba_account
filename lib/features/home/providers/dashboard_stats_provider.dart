import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../programs/providers/program_provider.dart';
import '../../users/providers/user_provider.dart';
import '../models/dashboard_stats.dart';

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final programsAsync = ref.watch(programProvider);
  final usersAsync = ref.watch(usersProvider);

  if (programsAsync.isLoading || usersAsync.isLoading) {
    return const DashboardStats.empty();
  }

  final programs = programsAsync.value ?? [];
  final users = usersAsync.value ?? [];

  double income = 0;
  double expense = 0;

  for (final program in programs) {
    income += program.income;
    expense += program.expense;
  }

  return DashboardStats(
    totalIncome: income,
    totalExpense: expense,
    balance: income - expense,
    totalPrograms: programs.length,
    totalUsers: users.length,
    totalTransactions: 0, // We'll add this later.
  );
});
