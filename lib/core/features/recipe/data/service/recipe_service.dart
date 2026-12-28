import 'package:pora/core/features/recipe/data/datasource/ai_recipe_parser.dart';
import 'package:pora/core/features/recipe/data/datasource/recipe_scraper.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/features/recipe/domain/recipe_import_failure.dart';
import 'package:pora/core/features/recipe/domain/repository/recipe_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/extensions/either.dart';

class RecipeService implements RecipeRepository {
  final RecipeScraper scraper;

  const RecipeService({required this.scraper});

  @override
  Future<Either<Failure, RecipeEntity>> parseFromUrl(
    String url, {
    String languageCode = 'en',
  }) async {
    if (url.trim().isEmpty) {
      return Left(
        const RecipeImportFailure(
          'URL is empty',
          kind: RecipeScrapeErrorKind.invalidUrl,
        ),
      );
    }
    try {
      final recipe = await scraper.scrape(url, languageCode: languageCode);
      return Right(recipe);
    } on RecipeScrapeException catch (e) {
      return Left(RecipeImportFailure(e.message, kind: e.kind));
    } on RecipeAiException catch (e) {
      return Left(
        RecipeImportFailure(
          e.failure.message,
          kind: RecipeScrapeErrorKind.ai,
          cause: e.failure,
        ),
      );
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }
}
