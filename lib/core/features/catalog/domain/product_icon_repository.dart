import 'package:equatable/equatable.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Картинка и раздел товара, который не узнал каталог.
class ProductChoice extends Equatable {
  const ProductChoice({required this.icon, this.section = ''});

  /// Имя картинки, как в `ProductKind.art`.
  final String icon;

  /// Раздел магазина; пустой — сервер его не выбрал.
  final String section;

  @override
  List<Object?> get props => [icon, section];
}

/// Сохранённый ответ и когда его дал сервер.
typedef StoredChoice = ({ProductChoice choice, DateTime askedAt});

abstract class ProductIconRepository {
  /// Картинка и раздел для названия, которое не узнал каталог: выбирает
  /// AI на сервере или администратор.
  Future<Either<Failure, ProductChoice>> choose(String name);

  /// Уже полученные ответы по ключам названий.
  Future<Map<String, StoredChoice>> load();
  Future<void> save(Map<String, StoredChoice> icons);
}
