import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/catalog/domain/product_icon_repository.dart';
import 'package:pora/core/features/catalog/domain/product_icons.dart';
import 'package:pora/core/features/catalog/presentation/product_kinds.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

class _Repository implements ProductIconRepository {
  @override
  Future<Either<Failure, ProductChoice>> choose(String name) async =>
      Right(const ProductChoice(icon: 'pet'));

  @override
  Future<Map<String, StoredChoice>> load() async => {};

  @override
  Future<void> save(Map<String, StoredChoice> icons) async {}
}

void main() {
  tearDown(() => GetIt.I.reset());

  testWidgets('picture appears when the server has chosen it', (tester) async {
    GetIt.I.registerSingleton(ProductIcons(repository: _Repository()));
    await tester.pumpWidget(
      ProductKinds(
        names: const ['Когтеточка'],
        builder: (_, kinds) =>
            Text(kinds.single.art, textDirection: TextDirection.ltr),
      ),
    );
    expect(find.text('bag'), findsOne);
    await tester.pumpAndSettle();
    expect(find.text('pet'), findsOne);
  });
}
