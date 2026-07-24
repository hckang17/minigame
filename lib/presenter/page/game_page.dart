import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart'; // 🔥 추가
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mygame/model/item_effect_activation.dart';
import 'package:mygame/provider/setting_data_provider.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/services/item_effect_engine.dart';
import 'package:mygame/source/maps/map_base.dart';
import 'package:mygame/source/maps/map_definition.dart';
import 'package:mygame/source/maps/map_register.dart';

import 'package:mygame/presenter/widget/game_hp_bar.dart';
import 'package:mygame/presenter/widget/game_scoreboard_widget.dart';
import 'package:mygame/presenter/widget/game_timer_widget.dart';
import 'package:mygame/presenter/widget/ingame_top_bar.dart';
import 'package:mygame/presenter/widget/gameover_overlay.dart';
import 'package:mygame/presenter/widget/item_effect_notice.dart';
import 'package:mygame/presenter/widget/rule_overlay.dart';
import 'package:mygame/presenter/widget/pause_overlay.dart';

/*
  실제로 게임이 작동하는 부분
*/

class GamePage extends ConsumerStatefulWidget {
  const GamePage({
    super.key,
    required this.mapCode, // 🔥 GameLoadingPage에서 넘어오는 mapCode
  });

  final String mapCode;

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage>
    with WidgetsBindingObserver {
  // late final Map1Game game;
  // late final Map2Game game_2;
  late final BaseStageGame game;

  // 🔹 맵 메타데이터 (이름, 규칙 텍스트 등)
  late final MapDefinition _mapDef;
  late final String _fullRuleText;

  // 🔹 사운드 볼륨
  late final double _sfxVolume; //
  late final List<ItemEffectActivation> _passiveItemEffects;

  // 🔹 프리게임(규칙 안내) 오버레이 상태
  bool _showRuleOverlay = true;
  bool _isPaused = false;
  String _displayedRuleText = '';
  Timer? _typingTimer;

  // 한 글자 출력마다의 간격
  static const Duration _charDelay = Duration(milliseconds: 60);
  // 타이핑이 끝난 뒤, 실제 게임 시작까지 기다릴 추가 시간
  static const Duration _afterTypingDelay = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 1) 맵 정의 가져오기 (이름 + 규칙 텍스트)
    _mapDef = MapRegistry.of(widget.mapCode);
    _fullRuleText = _mapDef.ruleText;

    final setting = ref.read(settingProvider);
    final userData = ref.read(userDataProvider);

    _sfxVolume = setting.sfxVolume; // 🔥 효과음 볼륨 저장
    _passiveItemEffects =
        ItemEffectRuntime(userData.equippedItems).passiveActivations;

    // game = Map1Game(
    //   setting: setting,
    //   userData: userData,
    // );

    // 🔥 2) 여기서 mapCode에 맞는 실제 게임 인스턴스를 생성
    game = _mapDef.createGame(setting, userData);

    // 🔥 일단 게임 엔진을 멈춰둔다 (타이핑 끝나고 시작할 것)
    // game.pauseEngine();

    // 🔥 규칙 텍스트 타이핑 애니메이션 시작
    _startTypingAnimation();
  }

  void _startTypingAnimation() {
    _typingTimer?.cancel();

    int index = 0;
    final text = _fullRuleText;

    _typingTimer = Timer.periodic(_charDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (index >= text.length) {
        // 모두 타이핑 완료
        timer.cancel();

        // 조금 더 보여줬다가 게임 시작
        Future.delayed(_afterTypingDelay, () {
          if (!mounted) return;
          setState(() {
            _showRuleOverlay = false;
          });

          // 🔊 게임 시작 이펙트
          FlameAudio.play(
            'effects/game_start_echo.mp3',
            volume: _sfxVolume,
          );

          // 실제 스테이지 시작 시점에 횟수제 아이템을 차감한다.
          // Provider 변경을 build/initState 생명주기 밖에서 수행하기 위함이다.
          ref.read(userDataProvider.notifier).consumeEquippedItemUses();

          // game.resumeEngine(); // 🔥 실제 게임 시작
          game.startStage();
        });
        return;
      }

      setState(() {
        index++;
        _displayedRuleText = text.substring(0, index);
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _typingTimer?.cancel();
    // game.stop(); // FlameGame 정리(선택)
    super.dispose();
  }

  void _goBackHome(BuildContext context) {
    if (_isPaused) {
      game.resumeEngine();
    }
    Navigator.of(context).pop();
  }

  void _togglePause() {
    if (game.isGameOverNotifier.value) return;

    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        game.pauseEngine();
      } else {
        game.resumeEngine();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed ||
        game.isGameOverNotifier.value ||
        _isPaused) {
      return;
    }

    game.pauseEngine();
    if (mounted) {
      setState(() => _isPaused = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double topBarHeight = 60.h;
    final double bottomBarHeight = 40.h;

    // ✅ 상태바/노치 높이
    final padding = MediaQuery.of(context).padding;
    final double safeTop = padding.top;

    return Scaffold(
      backgroundColor: Colors.black,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xff081827),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemStatusBarContrastEnforced: false,
        ),
        child: ValueListenableBuilder<bool>(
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
                    child: ClipRect(
                      child: GameWidget<BaseStageGame>(
                        game: game,
                      ),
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

                // ③ 상단 HUD
                if (!isGameOver)
                  Positioned(
                    top: 0.h,
                    left: 0,
                    right: 0,
                    child: ColoredBox(
                      color: const Color(0xff081827),
                      child: SafeArea(
                        bottom: false,
                        child: SizedBox(
                          height: topBarHeight,
                          child: GameTopBar(
                            mapName: _mapDef.name, // 🔥 맵 이름도 레지스트리에서
                            isPaused: _isPaused,
                            onPressedPause: _togglePause,
                          ),
                        ),
                      ),
                    ),
                  ),

                if (!isGameOver)
                  Positioned(
                    top: safeTop + topBarHeight + 44.h,
                    right: 8.w,
                    child: SizedBox(
                      width: (MediaQuery.sizeOf(context).width - 24.w)
                          .clamp(180.0, 310.0),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ItemEffectNoticeQueue(
                          activations: game.itemEffectActivations,
                        ),
                      ),
                    ),
                  ),

                // ④ 하단 HP 바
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
                          currentHpListenable: game.playerCurrentHp,
                          maxHpListenable: game.playerMaxHp,
                        ),
                      ),
                    ),
                  ),

                // ⑤ 게임오버 오버레이
                if (isGameOver)
                  GameOverOverlay(
                    elapsedTime: game.elapsedTime.value,
                    score: game.score.value,
                    playerAbility: game.rewardAbility,
                    itemEffectActivations: game.resultItemEffectActivations,
                    onPressedHome: () => _goBackHome(context),
                  ),

                if (_isPaused && !isGameOver)
                  PauseOverlay(
                    onResume: _togglePause,
                    onExit: () => _goBackHome(context),
                  ),

                // ⑥ 🔥 프리게임 규칙 안내 오버레이 (분리된 위젯 사용)
                if (_showRuleOverlay)
                  RuleOverlay(
                    text: _displayedRuleText,
                    aboveBoard: _passiveItemEffects.isEmpty
                        ? null
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: AnimatedItemEffectNoticeStack(
                              key: const ValueKey(
                                'pregame_passive_item_effects',
                              ),
                              activations: _passiveItemEffects,
                            ),
                          ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
