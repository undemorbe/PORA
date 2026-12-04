// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'week_menu_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$WeekMenuStore on _WeekMenuStoreBase, Store {
  Computed<bool>? _$isCompleteComputed;

  @override
  bool get isComplete => (_$isCompleteComputed ??= Computed<bool>(
    () => super.isComplete,
    name: '_WeekMenuStoreBase.isComplete',
  )).value;
  Computed<List<MenuPurchase>>? _$purchasesComputed;

  @override
  List<MenuPurchase> get purchases =>
      (_$purchasesComputed ??= Computed<List<MenuPurchase>>(
        () => super.purchases,
        name: '_WeekMenuStoreBase.purchases',
      )).value;
  Computed<List<RecipeIngredient>>? _$selectedComputed;

  @override
  List<RecipeIngredient> get selected =>
      (_$selectedComputed ??= Computed<List<RecipeIngredient>>(
        () => super.selected,
        name: '_WeekMenuStoreBase.selected',
      )).value;

  late final _$mealsAtom = Atom(
    name: '_WeekMenuStoreBase.meals',
    context: context,
  );

  @override
  ObservableList<MenuMeal> get meals {
    _$mealsAtom.reportRead();
    return super.meals;
  }

  @override
  set meals(ObservableList<MenuMeal> value) {
    _$mealsAtom.reportWrite(value, super.meals, () {
      super.meals = value;
    });
  }

  late final _$servingsAtom = Atom(
    name: '_WeekMenuStoreBase.servings',
    context: context,
  );

  @override
  int get servings {
    _$servingsAtom.reportRead();
    return super.servings;
  }

  @override
  set servings(int value) {
    _$servingsAtom.reportWrite(value, super.servings, () {
      super.servings = value;
    });
  }

  late final _$productsAtom = Atom(
    name: '_WeekMenuStoreBase.products',
    context: context,
  );

  @override
  List<ProductEntity> get products {
    _$productsAtom.reportRead();
    return super.products;
  }

  @override
  set products(List<ProductEntity> value) {
    _$productsAtom.reportWrite(value, super.products, () {
      super.products = value;
    });
  }

  late final _$toggledAtom = Atom(
    name: '_WeekMenuStoreBase.toggled',
    context: context,
  );

  @override
  ObservableSet<String> get toggled {
    _$toggledAtom.reportRead();
    return super.toggled;
  }

  @override
  set toggled(ObservableSet<String> value) {
    _$toggledAtom.reportWrite(value, super.toggled, () {
      super.toggled = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_WeekMenuStoreBase.isLoading',
    context: context,
  );

  @override
  bool get isLoading {
    _$isLoadingAtom.reportRead();
    return super.isLoading;
  }

  @override
  set isLoading(bool value) {
    _$isLoadingAtom.reportWrite(value, super.isLoading, () {
      super.isLoading = value;
    });
  }

  late final _$failureAtom = Atom(
    name: '_WeekMenuStoreBase.failure',
    context: context,
  );

  @override
  Failure? get failure {
    _$failureAtom.reportRead();
    return super.failure;
  }

  @override
  set failure(Failure? value) {
    _$failureAtom.reportWrite(value, super.failure, () {
      super.failure = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    '_WeekMenuStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$refreshProductsAsyncAction = AsyncAction(
    '_WeekMenuStoreBase.refreshProducts',
    context: context,
  );

  @override
  Future<void> refreshProducts() {
    return _$refreshProductsAsyncAction.run(() => super.refreshProducts());
  }

  late final _$generateAsyncAction = AsyncAction(
    '_WeekMenuStoreBase.generate',
    context: context,
  );

  @override
  Future<void> generate({
    required String languageCode,
    String cuisine = '',
    String wishes = '',
    bool resume = false,
  }) {
    return _$generateAsyncAction.run(
      () => super.generate(
        languageCode: languageCode,
        cuisine: cuisine,
        wishes: wishes,
        resume: resume,
      ),
    );
  }

  late final _$_WeekMenuStoreBaseActionController = ActionController(
    name: '_WeekMenuStoreBase',
    context: context,
  );

  @override
  void toggle(MenuPurchase p) {
    final _$actionInfo = _$_WeekMenuStoreBaseActionController.startAction(
      name: '_WeekMenuStoreBase.toggle',
    );
    try {
      return super.toggle(p);
    } finally {
      _$_WeekMenuStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setServings(int value) {
    final _$actionInfo = _$_WeekMenuStoreBaseActionController.startAction(
      name: '_WeekMenuStoreBase.setServings',
    );
    try {
      return super.setServings(value);
    } finally {
      _$_WeekMenuStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _show(List<MenuMeal> ready) {
    final _$actionInfo = _$_WeekMenuStoreBaseActionController.startAction(
      name: '_WeekMenuStoreBase._show',
    );
    try {
      return super._show(ready);
    } finally {
      _$_WeekMenuStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
meals: ${meals},
servings: ${servings},
products: ${products},
toggled: ${toggled},
isLoading: ${isLoading},
failure: ${failure},
isComplete: ${isComplete},
purchases: ${purchases},
selected: ${selected}
    ''';
  }
}
