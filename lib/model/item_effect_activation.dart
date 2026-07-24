import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/ability/item_ability.dart';
import 'package:mygame/model/item.dart';

enum ItemEffectPhase { passive, inGame, result }

/// 아이템 효과가 실제로 적용된 한 건을 나타내는 UI 독립적인 도메인 이벤트.
class ItemEffectActivation {
  const ItemEffectActivation({
    required this.ownedItem,
    required this.item,
    required this.ability,
    required this.phase,
    required this.message,
  });

  final OwnedItem ownedItem;
  final GameItem item;
  final ItemAbility ability;
  final ItemEffectPhase phase;
  final String message;
}

class HpEffectResolution {
  const HpEffectResolution({
    required this.heal,
    required this.activations,
  });

  final int heal;
  final List<ItemEffectActivation> activations;
}

class RewardEffectResolution {
  const RewardEffectResolution({
    required this.ability,
    required this.activations,
  });

  final AbilityStats ability;
  final List<ItemEffectActivation> activations;
}
