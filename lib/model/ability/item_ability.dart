import 'package:mygame/model/ability/item_stat.dart';
import 'package:mygame/model/ability/item_trigger.dart';

/// 아이템 옵션 카탈로그가 생성하는 공통 런타임 모델.
abstract class ItemAbility {
  const ItemAbility({
    required this.id,
    required this.name,
    required this.catalogDescription,
    required this.stat,
    required this.value,
    required this.stackRule,
  });

  final String id;
  final String name;
  final String catalogDescription;
  final ItemStat stat;

  /// 비율 능력에서 0.2는 20%, 나머지 능력에서는 실제 가산 수치다.
  final double value;
  final ItemStackRule stackRule;

  ItemTrigger get trigger;
  bool get isPassive;

  bool get isRewardStat =>
      stat == ItemStat.goldFlat ||
      stat == ItemStat.expFlat ||
      stat == ItemStat.goldRate ||
      stat == ItemStat.expRate;

  String get description => catalogDescription;
}
