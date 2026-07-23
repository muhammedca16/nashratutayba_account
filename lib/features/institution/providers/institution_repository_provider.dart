import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/institution_repository.dart';

final institutionRepositoryProvider =
    Provider<InstitutionRepository>((ref) {
  return InstitutionRepository();
});