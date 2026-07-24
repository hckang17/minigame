import 'package:mygame/model/ability/item_ability.dart';
import 'package:mygame/model/ability/item_trigger.dart';

class ConditionalItemAbility extends ItemAbility {
  const ConditionalItemAbility({
    required super.id,
    required super.name,
    required super.catalogDescription,
    required super.stat,
    required super.value,
    required super.stackRule,
    required this.condition,
  });

  final ItemTrigger condition;

  @override
  ItemTrigger get trigger => condition;

  @override
  bool get isPassive => false;
}
