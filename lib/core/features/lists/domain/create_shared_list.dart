import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:pora/core/features/families/domain/usecase/create_family.dart';
import 'package:pora/core/features/families/domain/usecase/delete_family.dart';
import 'package:pora/core/features/lists/domain/usecase/create_list.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Создаёт общую группу: семью и список в ней. Возвращает id списка.
/// Если список создать не удалось (например, исчерпан лимит), удаляет
/// и семью — пустая группа нигде не видна.
Future<Either<Failure, String>> createSharedList(String name) async {
  final family = await GetIt.I<CreateFamilyUseCase>().call(name: name);
  if (family.isLeft) return Left(family.left);

  final String fid;
  try {
    fid = (jsonDecode(family.right) as Map<String, dynamic>)['id'] as String;
  } catch (_) {
    return Left(const ServerFailure('Family id missing'));
  }

  final list = await GetIt.I<CreateListUseCase>().call(name: name, fid: fid);
  if (list.isLeft) await GetIt.I<DeleteFamilyUseCase>().call(familyId: fid);
  return list;
}
