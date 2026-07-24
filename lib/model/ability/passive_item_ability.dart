import 'package:mygame/model/ability/item_ability.dart';
import 'package:mygame/model/ability/item_trigger.dart';

class PassiveItemAbility extends ItemAbility {
  const PassiveItemAbility({
    required super.id,
    required super.name,
    required super.catalogDescription,
    required super.stat,
    required super.value,
    required super.stackRule,
  });

  @override
  ItemTrigger get trigger => ItemTrigger.always;

  @override
  bool get isPassive => true;
}
