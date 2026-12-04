import 'package:pora/core/features/lists/domain/repository/lists_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// «Иду в магазин, что взять?» — push остальным членам семьи.
class StartShoppingTripUseCase {
  final ListsRepository listsRepository;

  const StartShoppingTripUseCase({required this.listsRepository});

  Future<Either<Failure, int>> call({required String lid}) =>
      listsRepository.startShoppingTrip(lid: lid);
}
