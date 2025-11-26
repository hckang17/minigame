import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mygame/model/setting.dart';
import 'package:mygame/provider/settingDataProvider.dart';
import 'package:mygame/provider/userDataProvider.dart';
import 'package:mygame/source/maps/map1/map1.dart';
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
  });

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  late final Map1Game game;

  @override
  void initState() {
    super.initState();

    final setting = ref.read(settingProvider);
    final userData = ref.read(userDataProvider);  // ⬅️ 현재 저장된 유저 데이터

    game = Map1Game(
      setting: setting,
      userData: userData,
    );
  }

  void _goBackHome(BuildContext context) {
    // 네 라우트 구조에 맞게 수정해줘
    // 예시1: 단순히 이전 화면으로
    Navigator.of(context).pop();

    // 예시2: 항상 Landing으로
    // Navigator.of(context).pushNamedAndRemoveUntil(
    //   AppRoutes.landing,
    //   (route) => false,
    // );
  }

  @override
  Widget build(BuildContext context) {
    final double topBarHeight = 70.h;
    final double bottomBarHeight = 30.h;

    // ✅ 상태바/노치 높이
    final padding = MediaQuery.of(context).padding;
    final double safeTop = padding.top;
    final double safeBottom = padding.bottom;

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
                  child: GameWidget<Map1Game>(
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

              // ③ 상단 HUD - 게임오버 시 남겨둘지 여부는 취향인데, 일단 유지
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
                        mapName: 'Map 1 - Tutorial',
                        onPressedPause: () {
                          // TODO: 일시정지 로직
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