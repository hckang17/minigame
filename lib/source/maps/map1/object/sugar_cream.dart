import 'package:mygame/source/maps/map1/map1.dart';
import 'package:mygame/source/maps/map1/map1_assets_const.dart';
import 'package:mygame/source/score_pickup.dart';

class SugarCream extends ScorePickup<Map1Game> {
  static const List<String> audioAssets = [Map1Assets.itemGetSfx];
  static const List<String> imageAssets = [Map1Assets.sugarCreamSkin];

  SugarCream({
    required super.initialPosition,
    super.scorePlus,
    super.size,
    super.velocity,
  }) : super(
          spritePath: Map1Assets.sugarCreamSkin,
        );
}
