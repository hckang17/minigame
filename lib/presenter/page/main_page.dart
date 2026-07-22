import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/main.dart';
import 'package:mygame/model/main_menu_item.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/presenter/widget/asset_or_icon.dart';
import 'package:mygame/presenter/widget/main_top_bar.dart';
import 'package:mygame/provider/setting_data_provider.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/router/app_router.dart';
import 'package:mygame/source/maps/map_definition.dart';
import 'package:mygame/source/maps/map_register.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> with RouteAware {
  @override
  void initState() {
    super.initState();
    _playWaitingRoomMusic();
  }

  void _playWaitingRoomMusic() {
    final setting = ref.read(settingProvider);
    FlameAudio.bgm.stop();
    FlameAudio.bgm.play('bgm/waitroom.mp3', volume: setting.bgmVolume);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _playWaitingRoomMusic();
  }

  void _changeSkin(int direction) {
    const skins = PlayerSkin.allSkins;
    final current = ref.read(userDataProvider).equipments.playerSkin;
    final currentIndex = skins.indexWhere((skin) => skin.id == current.id);
    final nextIndex = (currentIndex + direction + skins.length) % skins.length;
    ref.read(userDataProvider.notifier).setPlayerSkin(skins[nextIndex]);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openStageSelector() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xff122b40),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '스테이지 선택',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              for (var index = 0; index < MapRegistry.all.length; index++)
                _StageTile(
                  map: MapRegistry.all[index],
                  index: index,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    FlameAudio.bgm.stop();
                    Navigator.of(context).pushNamed(
                      AppRoutes.game,
                      arguments: MapRegistry.all[index].code,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _onMenuPressed(MainMenuItem item) {
    switch (item.action) {
      case MainMenuAction.character:
        _showMessage('좌우 화살표로 캐릭터 스킨을 변경할 수 있어요.');
      case MainMenuAction.item:
        _showMessage('아이템 메뉴는 다음 화면 연결을 준비 중입니다.');
      case MainMenuAction.quest:
      case MainMenuAction.achievement:
      case MainMenuAction.event:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDataProvider);
    final skin = user.equipments.playerSkin;

    return Scaffold(
      backgroundColor: const Color(0xff0b2132),
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(86),
        child: SafeArea(bottom: false, child: MainTopBar()),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff173f60), Color(0xff0a1c2b)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 720;
                  return Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                          child: Column(
                            children: [
                              if (wide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: _CharacterCard(
                                        skin: skin,
                                        onPrevious: () => _changeSkin(-1),
                                        onNext: () => _changeSkin(1),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      flex: 2,
                                      child: _AbilityCard(skin: skin),
                                    ),
                                  ],
                                )
                              else ...[
                                _CharacterCard(
                                  skin: skin,
                                  onPrevious: () => _changeSkin(-1),
                                  onNext: () => _changeSkin(1),
                                ),
                                const SizedBox(height: 12),
                                _AbilityCard(skin: skin),
                              ],
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _FeatureButton(
                                      title: '스테이지 선택',
                                      subtitle: '맵을 선택하고 모험을 시작하세요',
                                      fallbackIcon: Icons.map_rounded,
                                      assetPath: null,
                                      colors: const [
                                        Color(0xff176f75),
                                        Color(0xff153b60),
                                      ],
                                      onPressed: _openStageSelector,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: _FeatureButton(
                                      title: '상점',
                                      subtitle: '현재 이용할 수 없습니다',
                                      fallbackIcon: Icons.shopping_cart_rounded,
                                      assetPath: null,
                                      colors: [
                                        Color(0xff34404a),
                                        Color(0xff242e37)
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      _BottomMenu(
                        items: mainMenuItems,
                        onPressed: _onMenuPressed,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.skin,
    required this.onPrevious,
    required this.onNext,
  });

  final PlayerSkin skin;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 310,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xff79b6d5), width: 1.5),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12)],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/ui/background/background_bg1.jpg',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xaa071622)],
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.12),
            child: Image.asset(
              'assets/images/${skin.spritePath}',
              height: 205,
              filterQuality: FilterQuality.none,
              fit: BoxFit.contain,
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xcc123451),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(18)),
              ),
              child: const Text(
                '현재 착용 중인 스킨',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xdd102638),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  skin.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child:
                _ArrowButton(icon: Icons.chevron_left, onPressed: onPrevious),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _ArrowButton(icon: Icons.chevron_right, onPressed: onNext),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 38),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0x9910202e),
        foregroundColor: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: Colors.white38)),
      ),
    );
  }
}

class _AbilityCard extends StatelessWidget {
  const _AbilityCard({required this.skin});

  final PlayerSkin skin;

  @override
  Widget build(BuildContext context) {
    final ability = skin.skinAbility;
    final stats = <(IconData, Color, String, String)>[
      (
        Icons.favorite_rounded,
        const Color(0xff66e36c),
        '체력',
        '${3 + ability.maxHpBonus}'
      ),
      (
        Icons.directions_run_rounded,
        const Color(0xff65cfff),
        '이동 속도',
        '${(260 + ability.moveSpeedBonus).round()}'
      ),
      (
        Icons.monetization_on_rounded,
        const Color(0xffffc548),
        '골드 보너스',
        '+${(ability.goldBonusRateBonus * 100).round()}%'
      ),
      (
        Icons.auto_awesome_rounded,
        const Color(0xffd9a2ff),
        '경험치 보너스',
        '+${(ability.expBonusRateBonus * 100).round()}%'
      ),
    ];

    return Container(
      height: 310,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xcc102a40),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xff52718a), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '능력치 요약',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          for (final stat in stats)
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xff132f46),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Icon(stat.$1, color: stat.$2, size: 20),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(stat.$3,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    Text(stat.$4,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded, size: 18),
            label: const Text('자세히 보기'),
          ),
        ],
      ),
    );
  }
}

class _FeatureButton extends StatelessWidget {
  const _FeatureButton({
    required this.title,
    required this.subtitle,
    required this.fallbackIcon,
    required this.colors,
    this.assetPath,
    this.onPressed,
  });

  final String title;
  final String subtitle;
  final IconData fallbackIcon;
  final List<Color> colors;
  final String? assetPath;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : .48,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            height: 112,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: enabled ? const Color(0xff78d5d2) : Colors.white24),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black26,
                    border: Border.all(color: Colors.white38, width: 2),
                  ),
                  child: Center(
                    child: AssetOrIcon(
                      assetPath: assetPath,
                      fallbackIcon: fallbackIcon,
                      size: 34,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomMenu extends StatelessWidget {
  const _BottomMenu({required this.items, required this.onPressed});

  final List<MainMenuItem> items;
  final ValueChanged<MainMenuItem> onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      decoration: const BoxDecoration(
        color: Color(0xff091b2a),
        border: Border(top: BorderSide(color: Color(0xff29465d))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: Opacity(
                  opacity: item.enabled ? 1 : .38,
                  child: InkResponse(
                    onTap: item.enabled ? () => onPressed(item) : null,
                    radius: 36,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xff20384c),
                            border: Border.all(
                                color: const Color(0xff587188), width: 1.5),
                          ),
                          child: Center(
                            child: AssetOrIcon(
                              assetPath: item.assetPath,
                              fallbackIcon: item.fallbackIcon,
                              size: 27,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.label,
                          maxLines: 1,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile(
      {required this.map, required this.index, required this.onTap});

  final MapDefinition map;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const names = ['초원 스테이지', '설탕 숲 스테이지', '도전 스테이지'];
    const difficulties = ['쉬움', '보통', '어려움'];
    return Card(
      color: const Color(0xff19384f),
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xff24769b),
          child: Text('${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.w900)),
        ),
        title: Text(index < names.length ? names[index] : '스테이지 ${index + 1}'),
        subtitle: Text(index < difficulties.length
            ? '난이도 · ${difficulties[index]}'
            : '스테이지'),
        trailing: const Icon(Icons.play_arrow_rounded),
      ),
    );
  }
}
