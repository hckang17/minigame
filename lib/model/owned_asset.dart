import 'package:mygame/model/character_catalog.dart';
import 'package:mygame/services/ulid_service.dart';

class OwnedCharacter {
  const OwnedCharacter({
    required this.instanceId,
    required this.characterId,
    required this.acquiredAt,
  });

  factory OwnedCharacter.grant({
    required String characterId,
    String? instanceId,
    DateTime? acquiredAt,
  }) {
    return OwnedCharacter(
      instanceId:
          instanceId ?? UlidService.generate(prefix: 'chr', now: acquiredAt),
      characterId: characterId,
      acquiredAt: acquiredAt ?? DateTime.now(),
    );
  }

  factory OwnedCharacter.fromJson(Map<String, dynamic> json) {
    return OwnedCharacter(
      instanceId: json['instanceId'] as String,
      characterId: json['characterId'] as String,
      acquiredAt: DateTime.tryParse(json['acquiredAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String instanceId;
  final String characterId;
  final DateTime acquiredAt;

  CharacterDefinition get definition =>
      CharacterCatalog.characterOf(characterId);

  Map<String, dynamic> toJson() => {
        'instanceId': instanceId,
        'characterId': characterId,
        'acquiredAt': acquiredAt.toIso8601String(),
      };
}

class OwnedSkin {
  const OwnedSkin({
    required this.instanceId,
    required this.skinId,
    required this.acquiredAt,
  });

  factory OwnedSkin.grant({
    required String skinId,
    String? instanceId,
    DateTime? acquiredAt,
  }) {
    return OwnedSkin(
      instanceId:
          instanceId ?? UlidService.generate(prefix: 'skn', now: acquiredAt),
      skinId: skinId,
      acquiredAt: acquiredAt ?? DateTime.now(),
    );
  }

  factory OwnedSkin.fromJson(Map<String, dynamic> json) {
    return OwnedSkin(
      instanceId: json['instanceId'] as String,
      skinId: json['skinId'] as String,
      acquiredAt: DateTime.tryParse(json['acquiredAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String instanceId;
  final String skinId;
  final DateTime acquiredAt;

  Map<String, dynamic> toJson() => {
        'instanceId': instanceId,
        'skinId': skinId,
        'acquiredAt': acquiredAt.toIso8601String(),
      };
}

class InitialOwnedAssetCatalog {
  const InitialOwnedAssetCatalog._();

  static List<String> _characterIds = const [];
  static List<String> _skinIds = const [];

  static void load(Map<String, dynamic> json) {
    final characterIds = (json['characters'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((raw) => raw['characterId'] as String)
        .toList(growable: false);
    final skinIds = (json['skins'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((raw) => raw['skinId'] as String)
        .toList(growable: false);

    if (characterIds.isEmpty) {
      throw const FormatException('Initial character inventory is empty');
    }
    if (skinIds.isEmpty) {
      throw const FormatException('Initial skin inventory is empty');
    }
    if (characterIds.toSet().length != characterIds.length) {
      throw const FormatException(
        'Initial character inventory contains duplicate IDs',
      );
    }
    if (skinIds.toSet().length != skinIds.length) {
      throw const FormatException(
        'Initial skin inventory contains duplicate IDs',
      );
    }
    for (final id in characterIds) {
      if (!CharacterCatalog.charactersById.containsKey(id)) {
        throw FormatException(
          'Initial inventory references unknown character $id',
        );
      }
    }
    for (final id in skinIds) {
      if (!CharacterCatalog.skinsById.containsKey(id)) {
        throw FormatException('Initial inventory references unknown skin $id');
      }
    }

    _characterIds = List.unmodifiable(characterIds);
    _skinIds = List.unmodifiable(skinIds);
  }

  static List<OwnedCharacter> createCharacters({DateTime? acquiredAt}) =>
      _characterIds
          .map((id) => OwnedCharacter.grant(
                characterId: id,
                acquiredAt: acquiredAt,
              ))
          .toList(growable: false);

  static List<OwnedSkin> createSkins({DateTime? acquiredAt}) => _skinIds
      .map((id) => OwnedSkin.grant(skinId: id, acquiredAt: acquiredAt))
      .toList(growable: false);
}
