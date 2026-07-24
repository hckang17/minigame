import 'dart:collection';

import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/skin.dart';

class CharacterDefinition {
  const CharacterDefinition({
    required this.id,
    required this.name,
    required this.statProfileId,
    this.stageStatProfileIds = const {},
    this.enabled = true,
  });

  factory CharacterDefinition.fromJson(Map<String, dynamic> json) {
    return CharacterDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      statProfileId: json['statProfileId'] as String,
      stageStatProfileIds: Map.unmodifiable(
        (json['stageStatProfileIds'] as Map? ?? const {})
            .cast<String, String>(),
      ),
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  final String id;
  final String name;
  final String statProfileId;
  final Map<String, String> stageStatProfileIds;
  final bool enabled;

  AbilityStats get baseStats => CharacterCatalog.statProfileOf(statProfileId);

  AbilityStats statsForStage(String stageCode) {
    final profileId = stageStatProfileIds[stageCode] ?? statProfileId;
    return CharacterCatalog.statProfileOf(profileId);
  }
}

/// 캐릭터 기본 능력치와 스킨 보정치를 제공하는 읽기 전용 카탈로그다.
class CharacterCatalog {
  const CharacterCatalog._();

  static Map<String, AbilityStats> _statProfiles = const {};
  static Map<String, CharacterDefinition> _characters = const {};
  static Map<String, PlayerSkin> _skins = const {};
  static String _defaultStatProfileId = '';
  static String _defaultCharacterId = '';
  static String _defaultSkinId = '';

  static bool get isLoaded =>
      _statProfiles.isNotEmpty && _characters.isNotEmpty && _skins.isNotEmpty;

  static UnmodifiableMapView<String, AbilityStats> get statProfiles =>
      UnmodifiableMapView(_statProfiles);

  static UnmodifiableMapView<String, PlayerSkin> get skinsById =>
      UnmodifiableMapView(_skins);

  static UnmodifiableMapView<String, CharacterDefinition> get charactersById =>
      UnmodifiableMapView(_characters);

  static List<CharacterDefinition> get characters =>
      List.unmodifiable(_characters.values);

  static List<PlayerSkin> get skins => List.unmodifiable(_skins.values);

  static AbilityStats get defaultStats => statProfileOf(_defaultStatProfileId);
  static CharacterDefinition get defaultCharacter =>
      characterOf(_defaultCharacterId);
  static PlayerSkin get defaultSkin => skinOf(_defaultSkinId);

  static AbilityStats statProfileOf(String id) {
    final profile = _statProfiles[id];
    if (profile == null) {
      throw ArgumentError.value(id, 'id', 'Unknown character stat profile');
    }
    return profile;
  }

  static PlayerSkin skinOf(String id) => _skins[id] ?? defaultSkin;

  static CharacterDefinition characterOf(String id) {
    final character = _characters[id];
    if (character == null) {
      throw ArgumentError.value(id, 'id', 'Unknown character');
    }
    return character;
  }

  static void load(Map<String, dynamic> json) {
    final rawStatProfiles = json['statProfiles'] as List<dynamic>? ?? const [];
    final rawCharacters = json['characters'] as List<dynamic>? ?? const [];
    final rawSkins = json['skins'] as List<dynamic>? ?? const [];

    final statProfiles = <String, AbilityStats>{};
    for (final raw in rawStatProfiles.whereType<Map>()) {
      final data = Map<String, dynamic>.from(raw);
      final id = data['id'] as String? ?? '';
      if (id.isEmpty || statProfiles.containsKey(id)) {
        throw FormatException(
          'Invalid or duplicate character stat profile ID: $id',
        );
      }
      statProfiles[id] = AbilityStats.fromJson(data);
    }

    final characters = <String, CharacterDefinition>{};
    for (final raw in rawCharacters.whereType<Map>()) {
      final character =
          CharacterDefinition.fromJson(Map<String, dynamic>.from(raw));
      if (character.id.isEmpty || characters.containsKey(character.id)) {
        throw FormatException(
          'Invalid or duplicate character ID: ${character.id}',
        );
      }
      if (!statProfiles.containsKey(character.statProfileId)) {
        throw FormatException(
          '${character.id} references unknown stat profile '
          '${character.statProfileId}',
        );
      }
      for (final profileId in character.stageStatProfileIds.values) {
        if (!statProfiles.containsKey(profileId)) {
          throw FormatException(
            '${character.id} references unknown stage stat profile $profileId',
          );
        }
      }
      characters[character.id] = character;
    }

    final skins = <String, PlayerSkin>{};
    for (final raw in rawSkins.whereType<Map>()) {
      final skin = PlayerSkin.fromJson(Map<String, dynamic>.from(raw));
      if (skin.id.isEmpty || skins.containsKey(skin.id)) {
        throw FormatException('Invalid or duplicate skin ID: ${skin.id}');
      }
      skins[skin.id] = skin;
    }

    final defaultStatProfileId = json['defaultStatProfileId'] as String? ?? '';
    final defaultCharacterId = json['defaultCharacterId'] as String? ?? '';
    final defaultSkinId = json['defaultSkinId'] as String? ?? '';
    if (!statProfiles.containsKey(defaultStatProfileId)) {
      throw FormatException(
        'Unknown default character stat profile: $defaultStatProfileId',
      );
    }
    if (!skins.containsKey(defaultSkinId)) {
      throw FormatException('Unknown default skin: $defaultSkinId');
    }
    if (!characters.containsKey(defaultCharacterId)) {
      throw FormatException('Unknown default character: $defaultCharacterId');
    }

    _statProfiles = Map.unmodifiable(statProfiles);
    _characters = Map.unmodifiable(characters);
    _skins = Map.unmodifiable(skins);
    _defaultStatProfileId = defaultStatProfileId;
    _defaultCharacterId = defaultCharacterId;
    _defaultSkinId = defaultSkinId;
  }
}
