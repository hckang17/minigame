import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame/presenter/widget/ingame_top_bar.dart';
import 'package:mygame/presenter/widget/main_top_bar.dart';

import 'catalog_test_helper.dart';

void main() {
  setUpAll(loadTestCatalogs);

  void configureMobileView(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('메인 상단 Gold와 Diamond에 재화 PNG를 사용한다', (tester) async {
    configureMobileView(tester);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: MainTopBar(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    const goldPath = 'assets/images/currency/gold_coin.png';
    const diamondPath = 'assets/images/currency/diamond_single.png';
    final goldImage = tester.widget<Image>(
      find.byKey(const ValueKey(goldPath)),
    );
    final diamondImage = tester.widget<Image>(
      find.byKey(const ValueKey(diamondPath)),
    );

    expect((goldImage.image as AssetImage).assetName, goldPath);
    expect((diamondImage.image as AssetImage).assetName, diamondPath);
    expect(tester.takeException(), isNull);
  });

  testWidgets('인게임 상단바는 유저·맵·일시정지 3영역만 표시한다', (tester) async {
    configureMobileView(tester);
    var pausePressed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(400, 900),
          builder: (context, child) => MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: 60,
                  child: GameTopBar(
                    mapName: '슈가 초원',
                    onPressedPause: () => pausePressed = true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('ingame_user_icon')), findsOneWidget);
    expect(find.byKey(const ValueKey('ingame_nickname')), findsOneWidget);
    expect(find.text('Test01'), findsOneWidget);
    expect(find.byKey(const ValueKey('ingame_map_name')), findsOneWidget);
    expect(find.text('슈가 초원'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
    expect(find.text('10,000'), findsNothing);
    expect(find.text('5,000'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('ingame_pause_button')),
    );
    expect(pausePressed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
