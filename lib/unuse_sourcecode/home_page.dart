// import 'package:flame_audio/flame_audio.dart';
// import 'package:flutter/material.dart';
// import 'package:mygame/provider/settingDataProvider.dart';
// import 'game_page.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class HomePage extends ConsumerStatefulWidget {
//   const HomePage({super.key});

//   @override
//   ConsumerState<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends ConsumerState<HomePage> {

//   @override
//   void initState() {
//     super.initState();

//     final setting = ref.read(settingProvider);

//     // 🔊 웨이트룸 BGM 재생
//     FlameAudio.bgm.stop(); // 혹시 다른 BGM 재생 중이면 정지
//     FlameAudio.bgm.play(
//       'bgm/waitroom.mp3',
//       volume: setting.volume,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final setting = ref.watch(settingProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Map1'), // TODO :: Map이름 불러와서 넘겨주기.
//         centerTitle: true,
//       ),
//       body: Center(
//         child: ElevatedButton(
//           onPressed: () {
//             // TODO :: Map정보, Player정보, Setting정보, 나중에는 Ability도 다 넘겨줘야함.
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => GamePage(initialVolume: setting.volume),
//               ),
//             );
//           },
//           child: const Text('게임 시작'),
//         ),
//       ),
//     );
//   }
// }