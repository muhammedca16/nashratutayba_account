import 'package:flutter_riverpod/legacy.dart';

import '../models/transaction_filter.dart';

final transactionFilterProvider =
    StateProvider<TransactionFilter>(
  (ref) => TransactionFilter.all,
);