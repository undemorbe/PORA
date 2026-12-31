import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart'
    show DateFormat, NumberFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/add_item/presentation/item_labels.dart';
import 'package:pora/core/features/add_item/presentation/widgets/quantity_stepper.dart';
import 'package:pora/core/features/predictions_ai/presentation/ai_feedback.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/features/recipe/presentation/import_recipe.dart';
import 'package:pora/core/features/recipe/presentation/widgets/ingredient_row.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/features/week_menu/domain/week_menu.dart';
import 'package:pora/core/features/week_menu/presentation/store/week_menu_store.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/responsive.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Меню на неделю от AI и продукты для него.
@RoutePage()
class WeekMenuPage extends StatefulWidget {
  const WeekMenuPage({super.key});

  @override
  State<WeekMenuPage> createState() => _WeekMenuPageState();
}

class _WeekMenuPageState extends State<WeekMenuPage> {
  final _store = GetIt.I<WeekMenuStore>();
  final _cuisine = TextEditingController();
  final _wishes = TextEditingController();
  bool _adding = false;
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _cuisine.dispose();
    _wishes.dispose();
    super.dispose();
  }

  Future<void> _generate({bool resume = false}) async {
    FocusScope.of(context).unfocus();
    final allowed = await ensurePremium(
      context,
      source: 'week_menu',
      feature: PremiumFeature.weekMenu,
    );
    if (!allowed || !mounted) return;
    if (!await ConnectivityGuard.checkWrite(context) || !mounted) return;
    setState(() => _reported = false);
    await _store.generate(
      languageCode: Localizations.localeOf(context).languageCode,
      cuisine: _cuisine.text,
      wishes: _wishes.text,
      resume: resume,
    );
  }

  Future<void> _addToList() async {
    setState(() => _adding = true);
    await importRecipe(
      context,
      RecipeEntity(
        title: context.l10n.weekMenuTitle,
        sourceUrl: 'ai://week-menu',
        ingredients: _store.selected,
      ),
    );
    // Добавленное переходит в «уже в списке», повтор его не задублирует.
    await _store.refreshProducts();
    if (mounted) setState(() => _adding = false);
  }

  Future<void> _report() async {
    setState(() => _reported = true);
    final sent = await reportAiContent(
      context,
      question: 'Week menu. ${_cuisine.text}. ${_wishes.text}',
      answer: _store.meals.map((m) => m.toLine()).join('\n'),
    );
    if (mounted && !sent) setState(() => _reported = false);
  }

  FailureText _errorText(Failure failure) {
    final l = context.l10n;
    // Меню пришло не целиком: собранные дни уже на экране.
    if (failure is ServerFailure) {
      return FailureText(l.weekMenuFailed, l.errorTimeoutHint);
    }
    return aiFailureText(l, failure);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: AdaptiveContainer(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PoraSpacing.screen,
                ),
                child: ScreenBackHeader(title: l.weekMenuTitle),
              ),
              Expanded(
                child: Observer(
                  builder: (_) => ListView(
                    padding: const EdgeInsets.all(PoraSpacing.screen),
                    children: [
                      ..._form(),
                      for (var day = 1; day <= 7; day++) ..._day(day),
                      if (_store.meals.isNotEmpty) ...[
                        ..._purchases(available: false),
                        ..._purchases(available: true),
                        Text(
                          l.aiDisclaimer,
                          style: PoraText.small.copyWith(
                            color: context.colors.textMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: _reported ? null : _report,
                          child: Text(l.chatReportAi),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Observer(
                builder: (_) => _store.meals.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.all(PoraSpacing.screen),
                        child: SizedBox(
                          width: double.infinity,
                          child: PoraPrimaryButton(
                            label: l.recipeAddToListCta(_store.selected.length),
                            isLoading: _adding,
                            onPressed:
                                _store.selected.isEmpty || _store.isLoading
                                ? null
                                : _addToList,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _form() {
    final l = context.l10n;
    final failure = _store.failure;
    final resume =
        failure != null && _store.meals.isNotEmpty && !_store.isComplete;
    return [
      TextField(
        controller: _cuisine,
        maxLength: 60,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: l.weekMenuCuisine,
          hintText: l.weekMenuCuisineHint,
          counterText: '',
        ),
      ),
      const SizedBox(height: PoraSpacing.md),
      TextField(
        controller: _wishes,
        maxLength: 300,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: l.weekMenuWishes,
          hintText: l.weekMenuWishesHint,
          counterText: '',
        ),
      ),
      const SizedBox(height: PoraSpacing.md),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(l.weekMenuPeople, style: PoraText.bodyLarge),
          QuantityStepper(
            label: '${_store.servings}',
            onDecrement: _store.servings > 1
                ? () => _store.setServings(_store.servings - 1)
                : null,
            onIncrement: _store.servings < maxMenuServings
                ? () => _store.setServings(_store.servings + 1)
                : null,
          ),
        ],
      ),
      const SizedBox(height: PoraSpacing.md),
      // У готового меню главное действие — добавить продукты в список.
      if (_store.isComplete && !_store.isLoading)
        PoraOutlineButton(label: l.weekMenuGenerate, onPressed: _generate)
      else
        PoraPrimaryButton(
          label: resume ? l.weekMenuContinue : l.weekMenuGenerate,
          isLoading: _store.isLoading,
          onPressed: () => _generate(resume: resume),
        ),
      // Повторить — кнопкой выше: она же продолжает незаконченное меню.
      PoraErrorSlot(
        failure == null ? null : _errorText(failure),
        padding: const EdgeInsets.only(top: PoraSpacing.md),
      ),
      const SizedBox(height: PoraSpacing.lg),
    ];
  }

  List<Widget> _day(int day) {
    final meals = _store.meals.where((m) => m.slot.day == day).toList();
    if (meals.isEmpty) return const [];
    final locale = Localizations.localeOf(context).languageCode;
    // 1 января 2024 — понедельник.
    final name = DateFormat.EEEE(locale).format(DateTime(2024, 1, day));
    return [
      SectionLabel(toBeginningOfSentenceCase(name, locale)),
      PoraRowsCard(
        children: [
          for (final meal in meals)
            _MealRow(meal: meal, servings: _store.servings),
        ],
      ),
      const SizedBox(height: PoraSpacing.lg),
    ];
  }

  List<Widget> _purchases({required bool available}) {
    final l = context.l10n;
    final rows = _store.purchases.where((p) => p.available == available);
    if (rows.isEmpty) return const [];
    return [
      SectionLabel(available ? l.weekMenuHave : l.weekMenuToBuy),
      PoraRowsCard(
        children: [
          for (final p in rows)
            IngredientRow(
              name: p.name,
              qty:
                  '${l.quantityWithUnit(p.quantity, p.unit)} · '
                  '${l.weekMenuDishes(p.dishes)}',
              added: _store.isSelected(p),
              onTap: () => _store.toggle(p),
            ),
        ],
      ),
      const SizedBox(height: PoraSpacing.lg),
    ];
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({required this.meal, required this.servings});

  final MenuMeal meal;
  final int servings;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final muted = PoraText.small.copyWith(color: context.colors.textMuted);
    final type = switch (meal.slot.type) {
      MealType.breakfast => l.mealBreakfast,
      MealType.lunch => l.mealLunch,
      MealType.dinner => l.mealDinner,
    };
    final portion = l.weekMenuPortion(l.quantityWithUnit(meal.portion, 'г'));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: PoraSpacing.lg,
        vertical: PoraSpacing.md,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$type · $portion', style: muted),
            Text(meal.title, style: PoraText.itemTitle),
            Text(
              [
                for (final MenuIngredient(:name, :amount) in meal.ingredients)
                  '$name ${_amount(amount.value * servings, l.localeName)} '
                      '${l.unitName(amount.unit)}',
              ].join(', '),
              style: muted,
            ),
          ],
        ),
      ),
    );
  }

  /// «0.5», но «120» без дробной части.
  static String _amount(double value, String locale) => value >= 10
      ? '${value.round()}'
      : NumberFormat('0.##', locale).format(value);
}
