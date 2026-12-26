import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/domain/product_icon_repository.dart';
import 'package:pora/core/internal/logging/logger.dart';

/// Спрашивает у сервера картинки для товаров, которые [ProductCatalog]
/// не узнал, и учит его ответам. Слушатели узнают о новых картинках.
class ProductIcons extends ChangeNotifier {
  ProductIcons({required this._repository, this._now = DateTime.now});

  final ProductIconRepository _repository;
  final DateTime Function() _now;

  /// После сбоя сервер не дёргаем: картинка не срочная.
  static const _pause = Duration(minutes: 1);

  /// Дольше сервер название не примет.
  static const _maxName = 100;
  static const _maxStored = 500;
  static final _letter = RegExp(r'\p{L}', unicode: true);

  /// Известные ответы; порядок — от старых к новым.
  final _icons = <String, String>{};

  /// Ждут ответа: ключ → название, как его написал пользователь.
  final _queue = <String, String>{};
  final _asked = <String>{};
  Future<void>? _loading;
  bool _running = false;
  DateTime? _retryAt;

  /// Ставит название в очередь, если картинки для него ещё нет.
  void request(String name) {
    final trimmed = name.trim();
    if (trimmed.length > _maxName || !_letter.hasMatch(trimmed)) return;
    if (ProductCatalog.match(trimmed) != ProductCatalog.fallback) return;
    final key = ProductCatalog.keyOf(trimmed);
    if (_asked.contains(key) || _queue.containsKey(key)) return;
    if (_retryAt case final retryAt? when _now().isBefore(retryAt)) return;
    _queue[key] = trimmed;
    if (!_running) unawaited(_run());
  }

  Future<void> _run() async {
    _running = true;
    try {
      await (_loading ??= _load());
      while (_queue.isNotEmpty) {
        final MapEntry(:key, value: name) = _queue.entries.first;
        if (!_icons.containsKey(key) && !await _choose(key, name)) {
          _queue.clear();
          _retryAt = _now().add(_pause);
          return;
        }
        _asked.add(key);
        _queue.remove(key);
      }
    } finally {
      _running = false;
    }
  }

  Future<void> _load() async {
    try {
      _icons.addAll(await _repository.load());
      if (_icons.isEmpty) return;
      _icons.forEach(ProductCatalog.learn);
      notifyListeners();
    } catch (e, s) {
      Logger.talker.warning('Product icons failed to load', e, s);
    }
  }

  /// `false` — ответа нет, спросим позже.
  Future<bool> _choose(String key, String name) async {
    final res = await _repository.choose(name);
    if (res.isLeft) return false;
    // Картинку из новой версии приложения не запоминаем: обновится — покажет.
    if (!ProductCatalog.learn(key, res.right)) return true;
    _icons[key] = res.right;
    if (_icons.length > _maxStored) _icons.remove(_icons.keys.first);
    notifyListeners();
    try {
      await _repository.save(_icons);
    } catch (e, s) {
      Logger.talker.warning('Product icon was not saved', e, s);
    }
    return true;
  }
}
