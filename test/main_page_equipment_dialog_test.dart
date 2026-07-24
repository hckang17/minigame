import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/presenter/page/main_page.dart';
import 'package:mygame/provider/user_data_provider.dart';
import 'package:mygame/router/app_router.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  testWidgets('장착 아이템 Dialog에서 상세 확인 후 아이템을 해제한다', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final firstInstanceId =
        container.read(userDataProvider).equipments.itemSlots.first;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData.dark(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const MainPage(),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.takeException(),
      isNull,
      reason: 'initial main layout',
    );
    expect(find.text('장착 아이템'), findsNothing);
    expect(find.text('지혜의 휘장'), findsNothing);
    expect(find.text('레어'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('main_equipped_item_slot_0')),
    );
    await tester.pumpAndSettle();

    expect(find.text('지혜의 휘장'), findsWidgets);
    expect(find.text('아이템 능력치'), findsOneWidget);
    expect(find.text('EXP +20%'), findsOneWidget);
    expect(find.text('해제하기'), findsOneWidget);
    expect(find.text('변경하기'), findsOneWidget);
    expect(find.text('닫기'), findsWidgets);

    await tester.tap(find.text('닫기').last);
    await tester.pumpAndSettle();
    expect(find.text('아이템 능력치'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('main_equipped_item_slot_0')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('equipped_item_unequip_button')),
    );
    await tester.pumpAndSettle();

    expect(
      container.read(userDataProvider).equipments.itemSlots.first,
      isNull,
    );
    expect(
      container
          .read(userDataProvider)
          .equippedItems
          .any((item) => item.instanceId == firstInstanceId),
      isFalse,
    );
    expect(find.text('아이템을 장착 해제했습니다.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('변경하기는 아이템 인벤토리로 이동한다', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData.dark(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const MainPage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'initial main layout');

    await tester.tap(
      find.byKey(const ValueKey('main_equipped_item_slot_0')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('equipped_item_change_button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('아이템 정비'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
