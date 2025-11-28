import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mygame/model/setting.dart';
import 'package:mygame/provider/settingDataProvider.dart';
import 'package:mygame/provider/userDataProvider.dart';
import 'package:mygame/source/maps/map1/map1.dart';
import 'package:mygame/source/maps/map_base.dart';

import 'package:mygame/source/widget/game_hp_bar.dart';
import 'package:mygame/source/widget/game_scoreboard_widget.dart';
import 'package:mygame/source/widget/game_timer_widget.dart';
import 'package:mygame/source/widget/ingame_top_bar.dart';
import 'package:mygame/source/widget/gameover_overlay.dart';

/*
  실제로 게임이 작동하는 부분
*/

class GamePage extends ConsumerStatefulWidget {
  const GamePage({
    super.key,
    required this.mapCode,
  });

  /// 어떤 맵을 플레이할지 구분하는 코드 (예: "map1", "map2", ...)
  final String mapCode;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  late final BaseStageGame game;

  @override
  void initState() {
    super.initState();

    final setting = ref.read(settingProvider);
    final userData = ref.read(userDataProvider); // ⬅️ 현재 저장된 유저 데이터

    game = _createGameByMapCode(
      mapCode: widget.mapCode,
      setting: setting,
      userData: userData,
    );
  }

  /// mapCode에 따라 실제 Game 인스턴스를 생성
  BaseStageGame _createGameByMapCode({
    required String mapCode,
    required Setting setting,
    required userData, // 타입은 UserData
  }) {
    switch (mapCode) {
      case Map1Game.mapCode:
        return Map1Game(
          setting: setting,
          userData: userData,
        );
      // TODO: Map2Game, Map3Game 추가되면 아래에 case로 추가하면 됨.
      default:
        throw UnsupportedError('Unknown mapCode: $mapCode');
    }
  }

  void _goBackHome(BuildContext context) {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final double topBarHeight = 70.h;
    final double bottomBarHeight = 30.h;

    // ✅ 상태바/노치 높이
    final padding = MediaQuery.of(context).padding;
    final double safeTop = padding.top;
    // final double safeBottom = padding.bottom; // 필요하면 사용

    return Scaffold(
      backgroundColor: Colors.black,
      body: ValueListenableBuilder<bool>(
        valueListenable: game.isGameOverNotifier,
        builder: (context, isGameOver, child) {
          return Stack(
            children: [
              // ① 상단/하단 빼고 중앙 영역에만 게임 렌더
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: safeTop + topBarHeight,
                    bottom: bottomBarHeight,
                  ),
                  child: GameWidget(
                    game: game,
                  ),
                ),
              ),

              // ② Timer & Score (게임 화면 기준 좌상단/우상단) - 게임오버면 숨김
              if (!isGameOver) ...[
                Positioned(
                  left: 8.w,
                  top: safeTop + topBarHeight + 8.h,
                  child: GameTimerDisplay(
                    timeListenable: game.elapsedTime,
                  ),
                ),
                Positioned(
                  right: 8.w,
                  top: safeTop + topBarHeight + 8.h,
                  child: GameScoreDisplay(
                    scoreListenable: game.score,
                  ),
                ),
              ],

              // ③ 상단 HUD - 게임오버 시 숨김
              if (!isGameOver)
                Positioned(
                  top: 0.h,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: SizedBox(
                      height: topBarHeight,
                      child: GameTopBar(
                        mapName: game.mapName, // 🔥 각 맵이 알아서 이름 제공
                        onPressedPause: () {
                          game.pauseEngine();
                        },
                      ),
                    ),
                  ),
                ),

              // ④ 하단 HP 바 - 게임오버면 숨김
              if (!isGameOver)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: bottomBarHeight,
                      child: GameHpBar(
                        hpRatioListenable: game.playerHpRatio,
                      ),
                    ),
                  ),
                ),

              // ⑤ 게임오버 오버레이
              if (isGameOver)
                GameOverOverlay(
                  elapsedTime: game.elapsedTime.value,
                  score: game.score.value,
                  playerAbility: game.playerAbility,
                  onPressedHome: () => _goBackHome(context),
                ),
            ],
          );
        },
      ),
    );
  }
}
