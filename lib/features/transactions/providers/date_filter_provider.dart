import 'package:flutter_riverpod/legacy.dart';

import '../models/date_filter.dart';

final dateFilterProvider =
    StateProvider<DateFilter>(
  (ref) => DateFilter.all,
);