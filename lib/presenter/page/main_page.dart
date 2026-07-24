import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame/main.dart';
import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/ability/item_ability.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/main_menu_item.dart';
import 'package:mygame/model/skin.dart';
import 'package:mygame/presenter/widget/asset_or_icon.dart';
import 'package:mygame/presenter/widget/equipped_item_dialog.dart';
import 'package:mygame/presenter/widget/item_artwork.dart';
import 'package:mygame/presenter/widget/main_top_bar.dart';
import 'package:mygame/provider/setting_data_provider.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/router/app_router.dart';
import 'package:mygame/services/item_effect_engine.dart';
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
    final user = ref.read(userDataProvider);
    final skins = user.skins;
    final currentIndex = skins.indexWhere(
      (skin) => skin.instanceId == user.equipments.skinInstanceId,
    );
    final nextIndex = (currentIndex + direction + skins.length) % skins.length;
    ref.read(userDataProvider.notifier).equipSkin(skins[nextIndex].instanceId);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showEquippedItem(
    int slotIndex,
    OwnedItem ownedItem,
  ) async {
    final action = await EquippedItemDialog.show(
      context,
      ownedItem: ownedItem,
      item: ItemCatalog.of(ownedItem.itemId),
    );
    if (!mounted || action == null) return;

    switch (action) {
      case EquippedItemDialogAction.unequip:
        ref.read(userDataProvider.notifier).unequipItemAt(slotIndex);
        _showMessage('아이템을 장착 해제했습니다.');
      case EquippedItemDialogAction.change:
        await Navigator.of(context).pushNamed(AppRoutes.items);
    }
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
        Navigator.of(context).pushNamed(AppRoutes.items);
        return;
      case MainMenuAction.quest:
      case MainMenuAction.achievement:
      case MainMenuAction.event:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDataProvider);
    final skin = user.equippedPlayerSkin;
    final characterStats = user.equippedCharacterDefinition.baseStats;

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
                                        characterName: user
                                            .equippedCharacterDefinition.name,
                                        skin: skin,
                                        onPrevious: () => _changeSkin(-1),
                                        onNext: () => _changeSkin(1),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      flex: 2,
                                      child: _AbilityCard(
                                        skin: skin,
                                        baseStats: characterStats,
                                        equippedItems: user.equippedItems,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                _CharacterCard(
                                  characterName:
                                      user.equippedCharacterDefinition.name,
                                  skin: skin,
                                  onPrevious: () => _changeSkin(-1),
                                  onNext: () => _changeSkin(1),
                                ),
                              const SizedBox(height: 10),
                              _EquipmentPanel(
                                slots: user.equipments.itemSlots,
                                inventory: user.inventory,
                                onItemPressed: _showEquippedItem,
                                onEmptyPressed: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.items),
                              ),
                              if (!wide) ...[
                                const SizedBox(height: 10),
                                _AbilityCard(
                                  skin: skin,
                                  baseStats: characterStats,
                                  equippedItems: user.equippedItems,
                                ),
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
    required this.characterName,
    required this.skin,
    required this.onPrevious,
    required this.onNext,
  });

  final String characterName;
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    characterName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'CHARACTER',
                    style: TextStyle(
                      color: Color(0xff8fc7e6),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ],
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

class _EquipmentPanel extends StatelessWidget {
  const _EquipmentPanel({
    required this.slots,
    required this.inventory,
    required this.onItemPressed,
    required this.onEmptyPressed,
  });

  final List<String?> slots;
  final List<OwnedItem> inventory;
  final void Function(int slotIndex, OwnedItem item) onItemPressed;
  final VoidCallback onEmptyPressed;

  @override
  Widget build(BuildContext context) {
    final byInstanceId = {
      for (final owned in inventory) owned.instanceId: owned,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final slotSize = ((constraints.maxWidth - 36) / 4).clamp(48.0, 76.0);
        return SizedBox(
          height: slotSize + 8,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final instanceId = index < slots.length ? slots[index] : null;
              final owned =
                  instanceId == null ? null : byInstanceId[instanceId];
              final item = owned == null ? null : ItemCatalog.of(owned.itemId);
              return Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 12),
                child: _MainEquippedSlot(
                  key: ValueKey('main_equipped_item_slot_$index'),
                  slotIndex: index,
                  size: slotSize,
                  item: item,
                  onPressed: owned == null
                      ? onEmptyPressed
                      : () => onItemPressed(index, owned),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _MainEquippedSlot extends StatelessWidget {
  const _MainEquippedSlot({
    required this.slotIndex,
    required this.size,
    required this.item,
    required this.onPressed,
    super.key,
  });

  final int slotIndex;
  final double size;
  final GameItem? item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item?.name ?? '빈 아이템 슬롯 ${slotIndex + 1}',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(size * .16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size * .16),
          child: SizedBox.square(
            dimension: size,
            child: item == null
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x66102030),
                      borderRadius: BorderRadius.circular(size * .16),
                      border: Border.all(
                        color: const Color(0xff405b70),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: const Color(0xff6989a0),
                      size: size * .38,
                    ),
                  )
                : ItemArtwork(item: item!, size: size),
          ),
        ),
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
  const _AbilityCard({
    required this.skin,
    required this.baseStats,
    required this.equippedItems,
  });

  final PlayerSkin skin;
  final AbilityStats baseStats;
  final List<OwnedItem> equippedItems;

  @override
  Widget build(BuildContext context) {
    final character = skin.statBonuses;
    final itemAbility = ItemEffectRuntime(equippedItems).passiveAbility;
    final stats = <(IconData, Color, String, String, String?)>[
      (
        Icons.favorite_rounded,
        const Color(0xff66e36c),
        '체력',
        '${baseStats.maxHp + character.maxHp}',
        itemAbility.maxHp == 0 ? null : '${itemAbility.maxHp}',
      ),
      (
        Icons.directions_run_rounded,
        const Color(0xff65cfff),
        '이동 속도',
        '${(baseStats.moveSpeed + character.moveSpeed).round()}',
        itemAbility.moveSpeed == 0 ? null : '${itemAbility.moveSpeed.round()}',
      ),
      (
        Icons.monetization_on_rounded,
        const Color(0xffffc548),
        '골드 보너스',
        _rewardValue(
          rate: character.goldBonusRate,
          flat: character.goldBonus,
        ),
        _optionalRewardValue(
          rate: itemAbility.goldBonusRate,
          flat: itemAbility.goldBonus,
        ),
      ),
      (
        Icons.auto_awesome_rounded,
        const Color(0xffd9a2ff),
        '경험치 보너스',
        _rewardValue(
          rate: character.expBonusRate,
          flat: character.expBonus,
        ),
        _optionalRewardValue(
          rate: itemAbility.expBonusRate,
          flat: itemAbility.expBonus,
        ),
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
                    Flexible(
                      flex: 2,
                      child: _StatValue(
                        characterValue: stat.$4,
                        itemValue: stat.$5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => _showConditionalEffects(context),
            icon: const Icon(Icons.search_rounded, size: 18),
            label: const Text('더보기'),
          ),
        ],
      ),
    );
  }

  void _showConditionalEffects(BuildContext context) {
    final effects = <({GameItem item, ItemAbility ability})>[
      for (final owned in equippedItems)
        for (final ability in ItemCatalog.of(owned.itemId).abilities)
          if (owned.isUsableAt(DateTime.now()) && !ability.isPassive)
            (item: ItemCatalog.of(owned.itemId), ability: ability),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xff102a40),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '조건부 아이템 효과',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              const Text(
                '아래 효과는 능력치 합계에 포함되지 않으며 조건 달성 시 발동합니다.',
                style: TextStyle(color: Color(0xff9db6c9), fontSize: 12),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .52,
                ),
                child: effects.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          '장착 중인 조건부 효과가 없습니다.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xff9db6c9)),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: effects.length,
                        itemBuilder: (context, index) {
                          final effect = effects[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xff173750),
                              borderRadius: BorderRadius.circular(11),
                              border:
                                  Border.all(color: const Color(0xff38617e)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.bolt_rounded,
                                  color: Color(0xffffd45c),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        effect.item.name,
                                        style: const TextStyle(
                                          color: Color(0xff62c9ff),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        effect.ability.description,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatValue extends StatelessWidget {
  const _StatValue({
    required this.characterValue,
    required this.itemValue,
  });

  final String characterValue;
  final String? itemValue;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: RichText(
          textAlign: TextAlign.end,
          text: TextSpan(
            style: DefaultTextStyle.of(context).style.copyWith(
                  fontWeight: FontWeight.w900,
                ),
            children: [
              TextSpan(text: characterValue),
              if (itemValue != null) ...[
                TextSpan(
                  text: itemValue!.startsWith('-') ? ' ' : ' + ',
                  style: const TextStyle(color: Color(0xff7897ad)),
                ),
                TextSpan(
                  text: itemValue,
                  style: const TextStyle(color: Color(0xff62c9ff)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _rewardValue({required double rate, required int flat}) {
  final values = <String>[
    if (rate != 0) _signedValue((rate * 100).round(), suffix: '%'),
    if (flat != 0) _signedValue(flat),
  ];
  return values.isEmpty ? '+0%' : values.join(' · ');
}

String? _optionalRewardValue({required double rate, required int flat}) {
  if (rate == 0 && flat == 0) return null;
  final value = _rewardValue(rate: rate, flat: flat);
  return value.startsWith('+') ? value.substring(1) : value;
}

String _signedValue(int value, {String suffix = ''}) {
  return value > 0 ? '+$value$suffix' : '$value$suffix';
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
