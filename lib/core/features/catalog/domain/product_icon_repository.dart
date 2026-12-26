import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

abstract class ProductIconRepository {
  /// Картинка для названия, которое не узнал каталог: выбирает AI на сервере.
  Future<Either<Failure, String>> choose(String name);

  /// Уже выбранные картинки: ключ названия → имя картинки.
  Future<Map<String, String>> load();
  Future<void> save(Map<String, String> icons);
}
