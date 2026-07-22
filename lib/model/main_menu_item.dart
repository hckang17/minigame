import 'package:flutter/material.dart';

/// 메인 화면 메뉴의 표시 정보입니다.
///
/// [assetPath]에 이미지 경로를 지정하면 이미지가 우선 표시되고, 이미지가
/// 없거나 로드되지 않으면 [fallbackIcon]이 대신 표시됩니다.
enum MainMenuAction { character, item, quest, achievement, event }

class MainMenuItem {
  const MainMenuItem({
    required this.label,
    required this.action,
    required this.fallbackIcon,
    this.assetPath,
    this.enabled = true,
  });

  final String label;
  final MainMenuAction action;
  final IconData fallbackIcon;
  final String? assetPath;
  final bool enabled;
}

const mainMenuItems = <MainMenuItem>[
  MainMenuItem(
    label: '캐릭터',
    action: MainMenuAction.character,
    fallbackIcon: Icons.person_rounded,
  ),
  MainMenuItem(
    label: '아이템',
    action: MainMenuAction.item,
    fallbackIcon: Icons.backpack_rounded,
  ),
  MainMenuItem(
    label: '퀘스트',
    action: MainMenuAction.quest,
    fallbackIcon: Icons.assignment_rounded,
    enabled: false,
  ),
  MainMenuItem(
    label: '업적',
    action: MainMenuAction.achievement,
    fallbackIcon: Icons.emoji_events_rounded,
    enabled: false,
  ),
  MainMenuItem(
    label: '이벤트',
    action: MainMenuAction.event,
    fallbackIcon: Icons.card_giftcard_rounded,
    enabled: false,
  ),
];
