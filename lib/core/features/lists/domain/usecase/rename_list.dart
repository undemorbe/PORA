import 'package:pora/core/features/lists/domain/repository/lists_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

class RenameListUseCase {
  final ListsRepository listsRepository;

  const RenameListUseCase({required this.listsRepository});

  Future<Either<Failure, Success>> call({
    required String lid,
    required String name,
  }) => listsRepository.renameList(lid: lid, name: name);
}
