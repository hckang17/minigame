import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/ability/ability_stats.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/item_effect_activation.dart';
import 'package:mygame/presenter/widget/gameover_overlay.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  testWidgets('결과창 상단에 발동한 조건부 보너스를 쌓아 표시한다', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final medal = ItemCatalog.of('veteran_medal');
    const owned = OwnedItem(
      instanceId: 'medal',
      itemId: 'veteran_medal',
    );
    final activations = [
      ItemEffectActivation(
        ownedItem: owned,
        item: medal,
        ability: medal.mainAbility,
        phase: ItemEffectPhase.result,
        message: 'EXP +30% 보너스 적용!',
      ),
      ItemEffectActivation(
        ownedItem: owned,
        item: medal,
        ability: medal.secondaryAbilities.first,
        phase: ItemEffectPhase.result,
        message: '골드 +20% 보너스 적용!',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(400, 900),
          builder: (context, child) => MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: GameOverOverlay(
                elapsedTime: const Duration(seconds: 35),
                score: 20,
                playerAbility: AbilityStats.zero,
                itemEffectActivations: activations,
                onPressedHome: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('EXP +30% 보너스 적용!'), findsOneWidget);
    expect(find.text('골드 +20% 보너스 적용!'), findsOneWidget);
    expect(find.text('GAME OVER'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
