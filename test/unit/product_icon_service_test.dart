import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pora/core/features/catalog/data/product_icon_service.dart';
import 'package:pora/core/features/catalog/domain/product_icon_repository.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

class _Adapter implements HttpClientAdapter {
  Map<String, dynamic> body = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory tmp;
  late _Adapter adapter;
  late ProductIconService service;

  setUpAll(() {
    tmp = Directory.systemTemp.createTempSync('pora_product_icons_test');
    Hive.init(tmp.path);
  });

  tearDownAll(() async {
    await Hive.deleteBoxFromDisk('pora-cache');
    tmp.deleteSync(recursive: true);
  });

  setUp(() async {
    await HiveJsonCache.clear();
    adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = adapter;
    service = ProductIconService(apiClient: ApiClient(dio));
  });

  test(
    'reads the section and survives a server that does not send it',
    () async {
      adapter.body = {'icon': 'soap', 'section': 'Разное'};
      expect(
        (await service.choose('Бигуди')).right,
        const ProductChoice(icon: 'soap', section: 'Разное'),
      );
      adapter.body = {'icon': 'soap'};
      expect(
        (await service.choose('Бигуди')).right,
        const ProductChoice(icon: 'soap'),
      );
    },
  );

  test('saved answers are read back in the same order', () async {
    final StoredChoice older = (
      choice: const ProductChoice(icon: 'can', section: 'Бакалея'),
      askedAt: DateTime(2026, 12, 20),
    );
    final StoredChoice newer = (
      choice: const ProductChoice(icon: 'soap'),
      askedAt: DateTime(2026, 12, 26),
    );
    await service.save({'фонендоскоп': older, 'бигуди': newer});
    final loaded = await service.load();
    expect(loaded, {'фонендоскоп': older, 'бигуди': newer});
    expect(loaded.keys, ['фонендоскоп', 'бигуди']);
  });

  test('answers saved by the previous version are kept but stale', () async {
    await HiveJsonCache.put('product-icons-v1', {'бигуди': 'soap', 'сбой': 7});
    expect(await service.load(), {
      'бигуди': (
        choice: const ProductChoice(icon: 'soap'),
        askedAt: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    });
  });
}
