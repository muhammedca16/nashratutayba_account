import 'package:institution_account/models/recent_transaction_sort.dart';

enum RecentTransactionType { all, income, expense, offer }

enum RecentTransactionDate { all, today, week, month }

class RecentTransactionFilter {
  final String search;
  final RecentTransactionType type;
  final RecentTransactionDate date;
  final String? programId;
  final RecentTransactionSort sort;

  const RecentTransactionFilter({
    this.search = '',
    this.type = RecentTransactionType.all,
    this.date = RecentTransactionDate.all,
    this.programId,
    this.sort = RecentTransactionSort.newest,
  });

  RecentTransactionFilter copyWith({
    String? search,
    RecentTransactionType? type,
    RecentTransactionDate? date,
    Object? programId = _noChange,
    RecentTransactionSort? sort,
  }) {
    return RecentTransactionFilter(
      search: search ?? this.search,
      type: type ?? this.type,
      date: date ?? this.date,
      programId: identical(programId, _noChange)
          ? this.programId
          : programId as String?,
      sort: sort ?? this.sort,
    );
  }
}

const _noChange = Object();
