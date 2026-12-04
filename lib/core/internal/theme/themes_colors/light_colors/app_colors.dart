import 'package:material_ui/material_ui.dart';

/// Светлая палитра: белый лист, чёрный текст, один красный акцент.
/// Цвет на экран приносят картинки продуктов, а не интерфейс.
abstract class PoraColors {
  // Акцент. На белом и с белым текстом — контраст 4.7.
  static const Color primary = Color(0xFFD43D1F);
  static const Color primaryDark = Color(0xFFA82C12);
  static const Color primaryTint = Color(0xFFFDE7E1);

  // Нейтральные
  static const Color bg = Color(0xFFFFFFFF); // фон экранов и шторок
  static const Color surface = Color(0xFFF4F4F4); // карточки и поля
  static const Color ink = Color(0xFF191919);
  static const Color inkInverse = Color(0xFFFFFFFF); // текст на акценте
  static const Color textMuted = Color(0xFF5E5E5E);
  static const Color textSubtle = Color(0xFF6B6B6B);
  static const Color divider = Color(0xFFE6E6E6);
  static const Color border = Color(0xFFDEDEDE);

  // Цвета данных и статусов
  static const Color sage = Color(0xFF3C8C3A);
  static const Color sand = Color(0xFFF6C827);
  static const Color success = Color(0xFF2F7A34);
  static const Color danger = Color(0xFFB0123C);

  static const Color toggleOff = Color(0xFFC4C4C4);
  static const Color progressTrack = Color(0xFFE6E6E6);
}

/// Режим «В магазине»: синий экран с одной жёлтой кнопкой. Одинаков в обеих
/// темах — его читают на ходу, под яркими лампами.
abstract class PoraShopColors {
  static const Color bg = Color(0xFF1D3FBB);
  static const Color bgDark = Color(0xFF16319A);
  static const Color action = Color(0xFFFFD03B);
  static const Color onAction = Color(0xFF111111);
  static const Color text = Color(0xFFFFFFFF);
}
