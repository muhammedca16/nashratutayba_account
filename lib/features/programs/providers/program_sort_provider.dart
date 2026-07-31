import 'package:flutter_riverpod/legacy.dart';
import '../models/program_sort.dart';

final programSortProvider = StateProvider<ProgramSort>(
  (ref) => ProgramSort.updated,
);
