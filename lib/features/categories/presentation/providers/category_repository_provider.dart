import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/categories/data/repository/category_repository.dart';

/// [CategoryRepository] instance'ını sağlayan provider.
///
/// Repository stateless olduğu için lazy initialization yeterlidir.
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return const CategoryRepository();
});