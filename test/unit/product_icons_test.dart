import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/domain/product_icon_repository.dart';
import 'package:pora/core/features/catalog/domain/product_icons.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

class _Repository implements ProductIconRepository {
  Map<String, StoredChoice> stored = {};
  final asked = <String>[];
  Either<Failure, ProductChoice> Function(String name) answer = (_) =>
      Right(const ProductChoice(icon: 'soap', section: 'Разное'));

  @override
  Future<Either<Failure, ProductChoice>> choose(String name) async {
    asked.add(name);
    return answer(name);
  }

  @override
  Future<Map<String, StoredChoice>> load() async => {...stored};

  @override
  Future<void> save(Map<String, StoredChoice> icons) async =>
      stored = {...icons};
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

  StoredChoice choice(String icon, String section, {int daysAgo = 0}) => (
    choice: ProductChoice(icon: icon, section: section),
    askedAt: now.subtract(Duration(days: daysAgo)),
  );

  String art(String name) => ProductCatalog.match(name).art;

  test('unknown product gets the chosen picture and its section', () async {
    expect(ProductCatalog.match('Бигуди'), ProductCatalog.fallback);
    icons
      ..request('Бигуди ')
      ..request('бигуди');
    await pumpEventQueue();

    expect(repo.asked, ['Бигуди']);
    expect(ProductCatalog.match('БИГУДИ'), ProductCatalog.match('Мыло'));
    expect(repo.stored, {'бигуди': choice('soap', 'Разное')});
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
    repo.stored = {
      'фонендоскоп': choice('can', 'Бакалея'),
      'бумбокс': choice('bag', 'Разное'),
    };
    icons
      ..request('Фонендоскоп')
      ..request('Бумбокс');
    await pumpEventQueue();
    expect(repo.asked, isEmpty);
    expect(art('Фонендоскоп'), 'can');
    expect(ProductCatalog.match('Бумбокс'), ProductCatalog.fallback);
  });

  test('picture missing in this version is not stored', () async {
    repo.answer = (_) => Right(const ProductChoice(icon: 'spaceship'));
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

    repo.answer = (_) => Right(const ProductChoice(icon: 'can'));
    icons.request('Паяльник');
    await pumpEventQueue();
    expect(repo.asked, hasLength(1));

    now = now.add(const Duration(minutes: 2));
    icons.request('Паяльник');
    await pumpEventQueue();
    expect(repo.asked, ['Штатив', 'Паяльник']);
    expect(art('Паяльник'), 'can');
  });

  test('section comes from the answer, not from the picture', () async {
    repo.answer = (_) =>
        Right(const ProductChoice(icon: 'can', section: 'Молочное'));
    icons.request('Чечил');
    await pumpEventQueue();
    expect(ProductCatalog.match('Чечил').section, 'Молочное');
    expect(art('Чечил'), 'can');

    // Сервер без разделов или с разделом из новой версии: берём от картинки.
    for (final (name, section) in [('Чурчхела', ''), ('Гашпачо', 'Гараж')]) {
      repo.answer = (_) => Right(ProductChoice(icon: 'can', section: section));
      icons.request(name);
      await pumpEventQueue();
      expect(ProductCatalog.match(name).section, 'Бакалея');
    }
  });

  test('old answer is shown at once and asked again after a week', () async {
    repo.stored = {
      'секатор': choice('can', 'Бакалея', daysAgo: 8),
      'лобзик': choice('can', 'Бакалея', daysAgo: 6),
      'молоко': choice('can', 'Бакалея', daysAgo: 8),
    };
    repo.answer = (_) => Left(const NetworkFailure());
    icons
      ..request('Секатор')
      ..request('Лобзик')
      ..request('Молоко');
    await pumpEventQueue();
    expect(repo.asked, ['Секатор']);
    expect(art('Секатор'), 'can');

    now = now.add(const Duration(minutes: 2));
    changes = 0;
    repo.answer = (_) =>
        Right(const ProductChoice(icon: 'soap', section: 'Разное'));
    icons
      ..request('Секатор')
      ..request('Молоко');
    await pumpEventQueue();
    expect(repo.asked, ['Секатор', 'Секатор']);
    expect(art('Секатор'), 'soap');
    expect(changes, 1);
    expect(repo.stored.keys.last, 'секатор');
  });

  test('same answer after a week does not rebuild the lists', () async {
    repo.stored = {'стамеска': choice('soap', 'Разное', daysAgo: 8)};
    icons.request('Стамеска');
    await pumpEventQueue();
    expect(repo.asked, ['Стамеска']);
    // Только загрузка сохранённых ответов.
    expect(changes, 1);
    expect(repo.stored['стамеска'], choice('soap', 'Разное'));
  });
}
