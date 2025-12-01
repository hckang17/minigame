// lib/source/controller/player_input_controller.dart
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/foundation.dart';

import 'package:mygame/source/maps/map_base.dart';
import 'package:mygame/source/player.dart';

/// 🕹 공통 Player 입력 컨트롤러
/// - Web: 마우스 이동
/// - Mobile: 화면 드래그 상대 이동
class PlayerInputController {
  PlayerInputController({
    required this.game,
    required this.player,
  });

  final BaseStageGame game;
  final Player player;

  // 📌 드래그 기반 이동용 상태 (모바일 전용)
  Vector2? _dragStartPointer;        // 드래그 시작 시 손가락 위치 (Game 좌표)
  Vector2? _dragStartPlayerPosition; // 드래그 시작 시 Player 위치
  bool _isDragging = false;

  // ─────────────────────────────────────────
  // Web: 마우스 이동
  // ─────────────────────────────────────────
  void handleMouseMove(PointerHoverInfo info) {
    if (!kIsWeb) return;
    if (game.isGameOverNotifier.value) return;

    final globalPos = info.eventPosition.global;
    final gamePos = game.convertGlobalToLocalCoordinate(globalPos);

    player.position = gamePos;
  }

  // ─────────────────────────────────────────
  // Mobile: 드래그 시작 / 업데이트 / 종료
  // ─────────────────────────────────────────
  void handlePanStart(DragStartInfo info) {
    if (kIsWeb) return;
    if (game.isGameOverNotifier.value) return;

    final globalPos = info.eventPosition.global;
    final gamePos = game.convertGlobalToLocalCoordinate(globalPos);

    _isDragging = true;
    _dragStartPointer = gamePos.clone();
    _dragStartPlayerPosition = player.position.clone();
  }

  void handlePanUpdate(DragUpdateInfo info) {
    if (kIsWeb) return;
    if (!_isDragging) return;
    if (game.isGameOverNotifier.value) return;

    final globalPos = info.eventPosition.global;
    final gamePos = game.convertGlobalToLocalCoordinate(globalPos);

    final startPointer = _dragStartPointer;
    final startPlayerPos = _dragStartPlayerPosition;
    if (startPointer == null || startPlayerPos == null) return;

    final delta = gamePos - startPointer;
    player.position = startPlayerPos + delta;
  }

  void handlePanEnd() {
    if (kIsWeb) return;
    _isDragging = false;
    _dragStartPointer = null;
    _dragStartPlayerPosition = null;
  }
}
