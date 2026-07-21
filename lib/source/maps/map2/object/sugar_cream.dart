import 'package:mygame/source/maps/map2/map2.dart';
import 'package:mygame/source/maps/map2/map2_assets_const.dart';
import 'package:mygame/source/score_pickup.dart';

class SugarCream extends ScorePickup<Map2Game> {
  static const List<String> audioAssets = [Map2Assets.itemGetSfx];
  static const List<String> imageAssets = [Map2Assets.sugarCreamSkin];

  SugarCream({
    required super.initialPosition,
    super.scorePlus,
    super.size,
    super.velocity,
  }) : super(
          spritePath: Map2Assets.sugarCreamSkin,
        );
}
