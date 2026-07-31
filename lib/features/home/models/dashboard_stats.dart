class DashboardStats {
  final double totalIncome;
  final double totalExpense;
  final double balance;

  final int totalTransactions;
  final int totalPrograms;
  final int totalUsers;

  const DashboardStats({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.totalTransactions,
    required this.totalPrograms,
    required this.totalUsers,
  });

  const DashboardStats.empty()
    : totalIncome = 0,
      totalExpense = 0,
      balance = 0,
      totalTransactions = 0,
      totalPrograms = 0,
      totalUsers = 0;
}
