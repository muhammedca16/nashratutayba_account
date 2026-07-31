import 'package:flutter_riverpod/legacy.dart';
import 'package:institution_account/models/recent_transaction_filter.dart';
import 'package:institution_account/models/recent_transaction_sort.dart';


class RecentTransactionFilterNotifier
    extends StateNotifier<RecentTransactionFilter> {
  RecentTransactionFilterNotifier()
      : super(const RecentTransactionFilter());

  void setSearch(String value) {
    state = state.copyWith(search: value);
  }

  void setType(RecentTransactionType type) {
    state = state.copyWith(type: type);
  }

  void setDate(RecentTransactionDate date) {
    state = state.copyWith(date: date);
  }

  void setProgram(String? programId) {
    state = state.copyWith(programId: programId);
  }
  void setSort(RecentTransactionSort sort) {

  state = state.copyWith(sort: sort);
}
}

final recentTransactionFilterProvider =
    StateNotifierProvider<
        RecentTransactionFilterNotifier,
        RecentTransactionFilter>(
  (ref) => RecentTransactionFilterNotifier(),
);