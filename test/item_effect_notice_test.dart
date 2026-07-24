import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/model/item.dart';
import 'package:mygame/model/item_effect_activation.dart';
import 'package:mygame/presenter/widget/item_effect_notice.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  ItemEffectActivation activation({
    required String instanceId,
    required String itemId,
    required String message,
  }) {
    final item = ItemCatalog.of(itemId);
    return ItemEffectActivation(
      ownedItem: OwnedItem(instanceId: instanceId, itemId: itemId),
      item: item,
      ability: item.mainAbility,
      phase: ItemEffectPhase.inGame,
      message: message,
    );
  }

  testWidgets('동시에 들어온 아이템 효과를 한 건씩 순서대로 재생한다', (tester) async {
    final controller = StreamController<ItemEffectActivation>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: ItemEffectNoticeQueue(
              activations: controller.stream,
              displayDuration: const Duration(milliseconds: 200),
            ),
          ),
        ),
      ),
    );

    controller
      ..add(
        activation(
          instanceId: 'guardian',
          itemId: 'guardian_core',
          message: 'HP 3 회복!',
        ),
      )
      ..add(
        activation(
          instanceId: 'lucky',
          itemId: 'lucky_charm',
          message: 'EXP +25% 활성화!',
        ),
      );
    await tester.pump();

    expect(find.text('HP 3 회복!'), findsOneWidget);
    expect(find.text('EXP +25% 활성화!'), findsNothing);

    await tester.pump(const Duration(milliseconds: 210));
    expect(find.text('HP 3 회복!'), findsNothing);
    expect(find.text('EXP +25% 활성화!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 210));
    expect(find.text('EXP +25% 활성화!'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('시작 및 결과 효과는 모두 세로로 쌓아 표시한다', (tester) async {
    final activations = [
      activation(
        instanceId: 'guardian',
        itemId: 'guardian_core',
        message: '최대 HP +3',
      ),
      activation(
        instanceId: 'wisdom',
        itemId: 'wisdom_badge',
        message: 'EXP +20%',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: ItemEffectNoticeStack(activations: activations),
        ),
      ),
    );

    expect(find.text('최대 HP +3'), findsOneWidget);
    expect(find.text('EXP +20%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('시작 패시브 스택은 좌측으로 진입한 뒤 페이드아웃한다', (tester) async {
    final activations = [
      activation(
        instanceId: 'guardian',
        itemId: 'guardian_core',
        message: '최대 HP +3',
      ),
      activation(
        instanceId: 'wisdom',
        itemId: 'wisdom_badge',
        message: 'EXP +20%',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedItemEffectNoticeStack(
              activations: activations,
              displayDuration: const Duration(milliseconds: 200),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.text('최대 HP +3'), findsOneWidget);
    expect(find.text('EXP +20%'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(ItemEffectNoticeCard).first).dx,
      closeTo(0, .01),
    );

    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('최대 HP +3'), findsNothing);
    expect(find.text('EXP +20%'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
