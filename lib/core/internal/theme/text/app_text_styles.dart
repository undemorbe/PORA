import 'package:material_ui/material_ui.dart';

const String kPoraFontFamily = 'Rubik';

abstract class PoraText {
  // Цвет намеренно не задан: его даёт тема (DefaultTextStyle). Приглушённый
  // текст — `PoraText.caption.copyWith(color: context.colors.textMuted)`.
  static const TextStyle _base = TextStyle(
    fontFamily: kPoraFontFamily,
    height: 1.25,
    letterSpacing: 0,
  );

  /// 32 / Bold — самый крупный заголовок
  static final TextStyle display = _base.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  /// 28 / Bold — заголовок экрана
  static final TextStyle title = _base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// 20 / Bold — подзаголовок секции
  static final TextStyle heading = _base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  /// 18 / Medium — заголовок в навбаре
  static final TextStyle navTitle = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w500,
  );

  /// 16 / Medium — кнопки, акцентные строки
  static final TextStyle button = _base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w500,
  );

  /// 16 / Medium — крупный body
  static final TextStyle bodyLarge = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  /// 15 / Medium — названия товаров в строках
  static final TextStyle itemTitle = _base.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  /// 15 / Regular — обычный текст
  static final TextStyle body = _base.copyWith(fontSize: 15);

  /// 15 / Regular — подзаголовки
  static final TextStyle subtitle = _base.copyWith(fontSize: 15, height: 1.4);

  /// 13 / Regular — подписи, мета
  static final TextStyle caption = _base.copyWith(fontSize: 13, height: 1.4);

  /// 13 / Regular — мелкая мета (кол-во, частота)
  static final TextStyle small = _base.copyWith(fontSize: 13);

  /// 13 / Medium + трекинг — заголовки-разделители секций
  static final TextStyle overline = _base.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.6,
  );

  /// 12 / Medium — пилюли и подписи табов
  static final TextStyle micro = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  /// 22 / Bold + трекинг — код приглашения
  static final TextStyle code = _base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );
}
