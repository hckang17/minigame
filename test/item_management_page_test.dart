import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/presenter/page/item_management_page.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  testWidgets('모바일 화면에서 장착 슬롯과 보유 아이템을 표시한다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          themeMode: ThemeMode.dark,
          darkTheme: ThemeData.dark(),
          home: const ItemManagementPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('아이템 정비'), findsOneWidget);
    expect(find.text('현재 장착 중'), findsOneWidget);
    expect(find.text('보유 아이템'), findsOneWidget);
    expect(find.text('지혜의 휘장'), findsWidgets);
    expect(find.byType(Image), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
