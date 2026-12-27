import 'package:pora/core/features/brief/domain/entity/brief_product_list.dart';
import 'package:pora/core/features/brief/domain/usecases/get_brief.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/domain/entity/user_groups.dart';
import 'package:pora/core/features/groups/domain/repository/groups_repository.dart';
import 'package:pora/core/features/groups/domain/usecase/get_user_groups.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/delete_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/get_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/mark_item_bought.dart';
import 'package:pora/core/features/item_detail/domain/usecase/update_item.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/lists/domain/usecase/create_list.dart';
import 'package:pora/core/features/lists/domain/usecase/get_list_data.dart';
import 'package:pora/core/features/predictions_ai/domain/entity/ai_completion.dart';
import 'package:pora/core/features/predictions_ai/domain/entity/ai_message.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/apply_list_actions.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/user_lists.dart';
import 'package:pora/core/features/predictions_ai/domain/repository/ai_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

import 'fake_repositories.dart';

/// Отвечает по очереди; `null` — сбой сети.
class FakeAi implements AiRepository {
  FakeAi(this.answers);

  final List<String?> answers;
  final requests = <List<AiMessage>>[];
  final features = <String?>[];
  final cacheKeys = <String?>[];

  @override
  Future<Either<Failure, AiCompletionEntity>> chat({
    required List<AiMessage> messages,
    int maxTokens = 0,
    double temperature = 0,
    String? feature,
    String? cacheKey,
  }) async {
    final answer = answers[requests.length % answers.length];
    requests.add(messages);
    features.add(feature);
    cacheKeys.add(cacheKey);
    return answer == null
        ? Left(const NetworkFailure())
        : Right(AiCompletionEntity(content: answer));
  }
}

/// Один список «Продукты» из [shop].
class FakeGroups implements GroupsRepository {
  FakeGroups(this.shop);

  final FakeShop shop;

  @override
  Future<Either<Failure, UserGroupsEntity>> getUserGroups() async => Right(
    UserGroupsEntity(
      groups: [GroupEntity(list: ListModel.fromJson(listJson(shop.items)))],
    ),
  );
}

class NoBrief implements GetBriefUseCase {
  @override
  Future<BriefProductListEntity?> call() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LoadUserListsUseCase fakeLoadLists(FakeShop shop) => LoadUserListsUseCase(
  groups: GetUserGroupsUseCase(groupsRepository: FakeGroups(shop)),
  list: GetConcreteListUseCase(listsRepository: shop),
);

ApplyListActionsUseCase fakeApply(FakeShop shop) => ApplyListActionsUseCase(
  createList: CreateListUseCase(listsRepository: shop),
  addItem: AddItemUseCase(repository: shop),
  getItem: GetItemUseCase(repository: shop),
  updateItem: UpdateItemUseCase(repository: shop),
  markBought: MarkItemBoughtUseCase(repository: shop),
  deleteItem: DeleteItemUseCase(repository: shop),
);
