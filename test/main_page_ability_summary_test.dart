import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/presenter/page/main_page.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  testWidgets('메인 능력치에 캐릭터 수치와 아이템 패시브를 분리 표시한다', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const MainPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('능력치 요약'), findsOneWidget);
    expect(find.text('더보기'), findsOneWidget);

    final summaryValues = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((widget) => widget.text.toPlainText())
        .toList();
    expect(summaryValues, contains('8 + 3'));
    expect(summaryValues, contains('+0% + 20% · +20'));

    await tester.tap(find.text('더보기'));
    await tester.pumpAndSettle();

    expect(find.text('조건부 아이템 효과'), findsOneWidget);
    expect(find.text('수호자의 코어'), findsWidgets);
    expect(find.text('HP 30% 이하 시 HP 2 회복 · 1회'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
