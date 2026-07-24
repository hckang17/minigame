import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mygame/model/character_catalog.dart';
import 'package:mygame/model/ability/item_ability_catalog.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/owned_asset.dart';

/// 앱의 정적 게임 데이터를 JSON 에셋에서 한 번 읽어 초기화한다.
class CatalogService {
  const CatalogService._();

  static const _basePath = 'assets/data/catalog';
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static Future<void> initialize({
    AssetBundle? bundle,
    bool force = false,
  }) async {
    if (_initialized && !force) return;
    final source = bundle ?? rootBundle;

    final decoded = await Future.wait([
      _loadJson(source, '$_basePath/item_abilities.json'),
      _loadJson(source, '$_basePath/items.json'),
      _loadJson(source, '$_basePath/characters.json'),
      _loadJson(source, '$_basePath/initial_inventory.json'),
    ]);

    // 참조 대상부터 순서대로 초기화하여 잘못된 ID를 시작 단계에서 검출한다.
    ItemAbilityCatalog.load(decoded[0]);
    ItemCatalog.load(decoded[1]);
    CharacterCatalog.load(decoded[2]);
    InitialInventoryCatalog.load(decoded[3]);
    InitialOwnedAssetCatalog.load(decoded[3]);
    _initialized = true;
  }

  static Future<Map<String, dynamic>> _loadJson(
    AssetBundle bundle,
    String path,
  ) async {
    final content = await bundle.loadString(path);
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Catalog root must be an object: $path');
    }
    final version = decoded['schemaVersion'];
    if (version != 1) {
      throw FormatException(
        'Unsupported catalog schema version $version: $path',
      );
    }
    return decoded;
  }
}
