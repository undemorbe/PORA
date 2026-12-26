import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

/// Встроенные наборы: название и состав — строки ARB на языке приложения.
abstract final class BuiltinItemSets {
  static List<ItemSetEntity> all(AppLocalizations l) => [
    for (final (id, name, text) in [
      ('bbq', l.setBbqName, l.setBbqItems),
      ('breakfast', l.setBreakfastName, l.setBreakfastItems),
      ('cleaning', l.setCleaningName, l.setCleaningItems),
      ('baking', l.setBakingName, l.setBakingItems),
      ('trip', l.setTripName, l.setTripItems),
    ])
      ItemSetEntity.fromText(id: 'builtin-$id', name: name, text: text),
  ];
}
