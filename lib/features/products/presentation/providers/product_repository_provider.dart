import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ceyiz_listem/features/products/data/repository/product_repository.dart';

/// [ProductRepository] instance'ını sağlayan provider.
///
/// Repository stateless olduğu için lazy initialization yeterlidir.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return const ProductRepository();
});
