import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/domain/product_icon_repository.dart';
import 'package:pora/core/features/catalog/domain/product_icons.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

class _Repository implements ProductIconRepository {
  Map<String, String> stored = {};
  final asked = <String>[];
  Either<Failure, String> Function(String name) answer = (_) => Right('soap');

  @override
  Future<Either<Failure, String>> choose(String name) async {
    asked.add(name);
    return answer(name);
  }

  @override
  Future<Map<String, String>> load() async => {...stored};

  @override
  Future<void> save(Map<String, String> icons) async => stored = {...icons};
}

// Каталог помнит выученное до конца запуска: названия в тестах не повторяются.
void main() {
  late _Repository repo;
  late DateTime now;
  late ProductIcons icons;
  var changes = 0;

  setUp(() {
    repo = _Repository();
    now = DateTime(2026);
    changes = 0;
    icons = ProductIcons(repository: repo, now: () => now)
      ..addListener(() => changes++);
  });

  String art(String name) => ProductCatalog.match(name).art;

  test('unknown product gets the chosen picture and its section', () async {
    expect(ProductCatalog.match('Бигуди'), ProductCatalog.fallback);
    icons
      ..request('Бигуди ')
      ..request('бигуди');
    await pumpEventQueue();

    expect(repo.asked, ['Бигуди']);
    expect(ProductCatalog.match('БИГУДИ'), ProductCatalog.match('Мыло'));
    expect(repo.stored, {'бигуди': 'soap'});
    expect(changes, 1);
  });

  test('known products and names without letters are not sent', () async {
    icons
      ..request('Молоко')
      ..request('')
      ..request('123')
      ..request('🎉')
      ..request('щ' * 101);
    await pumpEventQueue();
    expect(repo.asked, isEmpty);
  });

  test('stored answer is used without a request', () async {
    repo.stored = {'фонендоскоп': 'can', 'бумбокс': 'bag'};
    icons
      ..request('Фонендоскоп')
      ..request('Бумбокс');
    await pumpEventQueue();
    expect(repo.asked, isEmpty);
    expect(art('Фонендоскоп'), 'can');
    expect(ProductCatalog.match('Бумбокс'), ProductCatalog.fallback);
  });

  test('picture missing in this version is not stored', () async {
    repo.answer = (_) => Right('spaceship');
    icons.request('Звездолёт');
    await pumpEventQueue();
    icons.request('Звездолёт');
    await pumpEventQueue();
    expect(repo.asked, ['Звездолёт']);
    expect(art('Звездолёт'), 'bag');
    expect(repo.stored, isEmpty);
  });

  test('failure stops the queue and is retried after a pause', () async {
    repo.answer = (_) => Left(const NetworkFailure());
    icons
      ..request('Штатив')
      ..request('Паяльник');
    await pumpEventQueue();
    expect(repo.asked, ['Штатив']);

    repo.answer = (_) => Right('can');
    icons.request('Паяльник');
    await pumpEventQueue();
    expect(repo.asked, hasLength(1));

    now = now.add(const Duration(minutes: 2));
    icons.request('Паяльник');
    await pumpEventQueue();
    expect(repo.asked, ['Штатив', 'Паяльник']);
    expect(art('Паяльник'), 'can');
  });
}
