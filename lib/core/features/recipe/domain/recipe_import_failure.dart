import 'package:pora/core/internal/errors/failure.dart';

/// Причина сбоя импорта рецепта — для аналитики и сообщения в UI.
enum RecipeScrapeErrorKind { invalidUrl, http, noIngredients, youtube, ai }

/// Сбой импорта рецепта с причиной [kind].
class RecipeImportFailure extends ServerFailure {
  const RecipeImportFailure(super.message, {required this.kind, this.cause});

  final RecipeScrapeErrorKind kind;

  /// Отказ AI, из-за которого страницу не удалось разобрать.
  final Failure? cause;

  @override
  List<Object?> get props => [message, kind, cause];
}
