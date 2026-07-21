import 'package:mygame/model/item_ability.dart';

class GameItem {
  final String id;
  final String name;
  final String spritePath;
  final ItemAbility ability;

  const GameItem({
    required this.id,
    required this.name,
    required this.spritePath,
    this.ability = ItemAbility.none,
  });

  static const sugarCream = GameItem(
    id: 'sugar_cream',
    name: 'Sugar Cream',
    spritePath: 'ally_skin/sugar_cream.png',
    ability: ItemAbility(score: 1),
  );
}
