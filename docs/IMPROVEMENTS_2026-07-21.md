# 구조 개선 반영 내역

`PROJECT_STRUCTURE.md`에서 확인한 제약을 기준으로 2026-07-21에 적용한 변경 내역이다.

## 반영된 항목

- 존재하지 않는 `effects/gameover.mp3` 공통 프리로드 참조 제거
- 에셋 로딩 실패 화면, 재시도, 돌아가기 동작 추가
- Pause/Resume 오버레이와 앱 비활성화 시 자동 Pause 추가
- 키보드 방향키/WASD 이동 활성화
- `bonusGold`, `bonusExp`를 안정적인 단일 `ValueNotifier`로 변경
- `Setting.isDebugMode`의 copy/JSON/Hive 보존 및 설정 UI 추가
- debug mode와 Flame 컴포넌트/히트박스 표시 연결
- `Collectible` 계약을 추가해 플레이어 몸체 히트박스에서 수집물을 확실히 처리
- `ScorePickup`으로 Map1/Map2 수집물 중복 제거
- `ScrollingStageGame`, `StagePlayer`, `StageEnemy`로 맵 공통 생명주기와 충돌 처리 통합
- Map3를 독립 게임, 패턴, 에셋 설정으로 구현하고 메인 화면에 노출
- 맵 설명을 실제 문구로 교체하고 썸네일 경로를 nullable로 변경
- 보상 계산을 UI에서 `RewardCalculator` 서비스로 분리
- 빈 Item/ItemAbility 모델 구현 및 빈 게임오버 페이지 제거
- 플레이어 가로 스프라이트시트 애니메이션 지원 연결
- Provider 파일명을 Dart 규칙에 맞는 snake_case로 변경
- 보상, 설정 JSON, 에셋 레지스트리 테스트 추가
- Flutter 3.44/JDK 21 환경에 맞춰 Android 빌드 도구를 Gradle 9.1.0, AGP 9.0.1, Kotlin 2.3.20, JVM 17로 갱신

## 새 공통 구조

```text
BaseStageGame
└─ ScrollingStageGame
   ├─ Map1Game
   ├─ Map2Game
   └─ Map3Game

Player
└─ StagePlayer<G>
   ├─ Map1Player
   ├─ Map2Player
   └─ Map3Player

Enemy
└─ StageEnemy<G>
   ├─ Map1Enemy
   ├─ Map2Enemy
   └─ Map3Enemy

InteractableObject
└─ ScorePickup<G> + Collectible
```

## 검증 명령

```powershell
dart analyze lib test
flutter test
flutter build apk --debug
```

새 에셋을 추가했을 때는 특히 `test/asset_registry_test.dart`가 실제 파일 존재 여부를 확인한다.
