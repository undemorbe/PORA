import 'package:material_ui/material_ui.dart';

/// Отступ внизу прокрутки, когда она проходит под прозрачной панелью вкладок.
/// С обычной панелью — ноль: `Scaffold` уже поднял содержимое над ней.
double underBarInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom;
