import 'package:flutter_riverpod/legacy.dart';
import 'package:institution_account/models/recent_transaction_sort.dart';

final recentTransactionSortProvider =
    StateProvider<RecentTransactionSort>(
  (ref) => RecentTransactionSort.newest,

);
