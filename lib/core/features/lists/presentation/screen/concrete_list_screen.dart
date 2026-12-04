import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/families/domain/entity/member.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/internal/network/websocket/app_websocket.dart';
import 'package:pora/core/internal/network/websocket/debouncer.dart';
import 'package:pora/core/internal/network/websocket/model/ws_data_model.dart';
import 'package:pora/core/features/lists/presentation/widgets/add_list_button.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_header.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_search_field.dart';
import 'package:pora/core/features/lists/presentation/widgets/section_builder.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/offline/outbox_replayer.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Concrete list screen.
///
/// `listId` — единственный обязательный аргумент. `listName`/`members`
/// опциональны: если не переданы (deeplink, тап из уведомления) —
/// подтягиваются из ответа `/lists/{lid}` (name из entity, members
/// собираются из `product.addedBy`).
@RoutePage()
class ListPage extends StatefulWidget {
  const ListPage({
    super.key,
    required this.listId,
    this.listName,
    this.members,
    this.ownerId,
  });

  final String listId;
  final String? listName;
  final List<MemberEntity>? members;
  final String? ownerId;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  late final ListStore listStore;
  bool _searchOpen = false;
  final _searchController = TextEditingController();
  StreamSubscription<WsDataModel>? _wsSub;
  final _debouncer = Debouncer();
  StreamSubscription<FlushOutcome>? _syncSub;
  ReactionDisposer? _queuedReaction;

  @override
  void initState() {
    super.initState();
    listStore = ListStore()..getConcreteList(lid: widget.listId);
    AnalyticsService.instance.logListOpened(widget.listId);
    _wsSub = AppWebsocket.instance.events.listen((event) {
      // Чужие списки не трогаем; эхо собственного toggle уже применено
      // оптимистично — повторно не грузим.
      if (event.lid != widget.listId) return;
      if (listStore.isSelfUpdated == true) return;
      _debouncer.call(_refresh);
    });
    // Очередь доехала до сервера (или отклонена) — сверяемся с сервером.
    // WS-эхо тут ненадёжно: сокет может переподключиться позже flush.
    _syncSub = GetIt.I<OutboxReplayer>().events.listen((_) {
      listStore.clearQueuedFlag();
      _debouncer.call(_refresh);
    });
    _queuedReaction = reaction<bool>((_) => listStore.lastWriteQueued, (
      queued,
    ) {
      if (queued && mounted) {
        PoraSnackbar.show(context, message: context.l10n.offlineSavedQueued);
      }
    });
  }

  Future<void> _refresh() => listStore.getConcreteList(lid: widget.listId);

  @override
  void dispose() {
    _searchController.dispose();
    _wsSub?.cancel();
    _debouncer.cancel();
    _syncSub?.cancel();
    _queuedReaction?.call();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        listStore.clearQuery();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: AddListButton(
        onTap: () async {
          final added = await context.router.push<bool>(
            AddItemRoute(lid: widget.listId),
          );
          // WS-эхо может не прийти (переподключение, своё событие) —
          // после успешного добавления перечитываем список сами.
          if (added == true && mounted) await _refresh();
        },
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          onRefresh: () => listStore.getConcreteList(lid: widget.listId),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              PoraSpacing.screen,
              PoraSpacing.sm,
              PoraSpacing.screen,
              100,
            ),
            children: [
              Observer(
                builder: (context) {
                  final title = widget.listName ?? listStore.list?.name ?? '';
                  final members = widget.members?.isNotEmpty == true
                      ? widget.members!
                      : listStore.derivedMembers;
                  return ListHeader(
                    title: title,
                    subtitle: members.length == 1
                        ? "${context.l10n.onlyYou} · ${context.l10n.productsCount(listStore.productsAmount)}"
                        : "${context.l10n.peopleCount(members.length)} · ${context.l10n.productsCount(listStore.productsAmount)}",
                    members: members,
                    onBack: () => context.router.maybePop(),
                    onSearch: _toggleSearch,
                    onRecipe: () async {
                      await context.router.push(
                        RecipeImportRoute(lid: widget.listId),
                      );
                      // Импорт мог добавить часть товаров даже с ошибками —
                      // перечитываем без оглядки на результат.
                      if (mounted) await _refresh();
                    },
                    onNotifications: () =>
                        context.router.push(const NotificationsRoute()),
                    onMembersTap: members.isEmpty
                        ? null
                        : () => context.router.push(
                            MembersRoute(
                              members: members,
                              ownerId: widget.ownerId,
                            ),
                          ),
                  );
                },
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: _searchOpen
                    ? Padding(
                        padding: const EdgeInsets.only(top: PoraSpacing.md),
                        child: ListSearchField(
                          controller: _searchController,
                          onChanged: listStore.setQuery,
                          onClose: _toggleSearch,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: PoraSpacing.xl),
              SectionBuilder(
                listStore: listStore,
                isPreview: false,
                lid: widget.listId,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
