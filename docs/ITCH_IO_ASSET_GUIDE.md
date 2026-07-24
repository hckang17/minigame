# itch.io 무료 에셋을 Flutter Flame에 적용하는 방법

이 문서는 다운로드한 itch.io 이미지 에셋을 이 프로젝트의 플레이어, 적, 수집물, 배경 및 애니메이션으로 안전하게 적용하는 전체 절차를 설명한다. 코드 예시는 현재 프로젝트 구조와 Flame 1.22 기준이다.

## 1. 적용 전에 가장 먼저 확인할 것

무료 다운로드 가능 여부와 게임에서 자유롭게 사용할 수 있는지는 같은 의미가 아니다. 에셋 페이지와 압축 파일 안의 `LICENSE`, `README`, `CREDITS`를 확인한다.

반드시 기록할 항목은 다음과 같다.

- 에셋 팩 이름
- 제작자 이름 또는 계정명
- 원본 itch.io 페이지 URL
- 다운로드한 날짜와 버전
- 라이선스 이름: CC0, CC BY 4.0, 자체 라이선스 등
- 상업적 사용 가능 여부
- 수정/재배포 가능 여부
- 크레딧 표기 의무와 요구 문구
- AI 학습, NFT, 에셋 자체 재판매 등 별도 금지 조건

권장 기록 위치는 아래와 같다.

```text
assets/
└─ licenses/
   ├─ asset_name_LICENSE.txt
   └─ THIRD_PARTY_ASSETS.md
```

에셋 페이지가 나중에 변경되거나 사라질 수 있으므로 라이선스 원문도 함께 보관하는 편이 안전하다. CC BY 계열이면 게임 크레딧 화면이나 배포 페이지에도 저작자와 링크를 표시해야 한다.

## 2. 원본과 런타임 에셋 분리

다운로드 압축 전체를 그대로 `assets/`에 넣지 않는 것을 권장한다. PSD, Aseprite 원본, 샘플 프로젝트, 중복 배율 이미지까지 앱에 포함될 수 있기 때문이다.

```text
project-root/
├─ asset_sources/                 원본 작업 파일; pubspec에 등록하지 않음
│  └─ pack_name/
│     ├─ *.aseprite
│     ├─ *.psd
│     └─ source_tileset.png
└─ assets/                        앱 실행에 실제 필요한 파일만 저장
   ├─ images/
   │  ├─ player_skin/pack_name/
   │  ├─ enemy_skin/pack_name/
   │  ├─ pickups/pack_name/
   │  ├─ backgrounds/pack_name/
   │  └─ tiles/pack_name/
   ├─ audio/
   └─ licenses/
```

이 저장소에 `asset_sources/`를 커밋할지는 원본 재배포 허용 여부와 팀 정책에 따라 결정한다. 라이선스가 원본 재배포를 금지하면 로컬 또는 별도 비공개 저장소에 보관한다.

파일 이름은 영문 소문자, 숫자, 밑줄만 사용하면 플랫폼별 경로 문제를 줄일 수 있다.

```text
권장: player_idle.png, enemy_bat_fly.png
비권장: Player Idle 최종본(수정).PNG
```

## 3. 이미지 형태 확인

에셋을 적용하기 전에 이미지 편집기나 Aseprite에서 다음을 확인한다.

| 확인 항목 | 의미 |
|---|---|
| 전체 이미지 크기 | 예: 192×32 px |
| 프레임 크기 | 예: 32×32 px |
| 프레임 수 | 예: 가로 6프레임 |
| 배치 방향 | 가로 한 줄, 세로, 여러 행 |
| padding/spacing | 프레임 사이 또는 가장자리 여백 |
| pivot 기준 | 발밑, 이미지 중앙 등 |
| 투명 배경 | PNG alpha 채널 존재 여부 |
| 픽셀 아트 여부 | nearest-neighbor 렌더링 필요 여부 |

현재 `PlayerSkin`의 애니메이션 메타데이터는 **여백 없는 가로 한 줄 시트**를 기준으로 한다. 여러 행, 프레임 간격 또는 불규칙 프레임이면 아래의 사용자 정의 애니메이션 방식을 사용해야 한다.

## 4. pubspec.yaml 등록

현재 프로젝트는 파일을 하나씩 등록하고 있다. 에셋이 많아지면 디렉터리 단위 등록이 관리하기 쉽다.

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/player_skin/
    - assets/images/enemy_skin/
    - assets/images/pickups/
    - assets/images/backgrounds/
    - assets/images/tiles/
    - assets/images/ui/
    - assets/audio/bgm/
    - assets/audio/effects/
    - assets/licenses/
```

주의할 점:

- YAML 들여쓰기는 공백 두 칸을 유지한다.
- 새 디렉터리를 등록한 뒤 `flutter pub get`을 실행한다.
- Flutter hot reload만으로 새 에셋이 감지되지 않으면 앱을 완전히 재시작한다.
- 파일명의 대소문자는 Windows에서 우연히 동작해도 Web/Linux에서 실패할 수 있으므로 코드와 정확히 맞춘다.

## 5. 이 프로젝트의 Flame 경로 규칙

Flutter 위젯과 Flame은 같은 파일을 서로 다른 형태의 문자열로 참조한다.

| 사용 위치 | 실제 파일 | 코드 경로 |
|---|---|---|
| Flame Images | `assets/images/enemy_skin/bat.png` | `enemy_skin/bat.png` |
| Flame Audio | `assets/audio/effects/hit.mp3` | `effects/hit.mp3` |
| Flutter `AssetImage` | `assets/images/ui/panel.png` | `assets/images/ui/panel.png` |

Flame은 기본적으로 이미지 앞에 `assets/images/`, 오디오 앞에 `assets/audio/`를 붙인다. Flame 코드에 `assets/images/`를 다시 쓰면 경로가 중복될 수 있다.

## 6. 단일 이미지 스프라이트 적용

### 적 이미지 교체

1. PNG를 `assets/images/enemy_skin/<pack>/`에 넣는다.
2. 맵 에셋 상수에 경로를 추가한다.

```dart
class Map1Assets {
  static const String bat = 'enemy_skin/my_pack/bat.png';
}
```

3. 적 생성자에서 경로, 표시 크기, 히트박스를 지정한다.

```dart
class BatEnemy extends Map1Enemy {
  static const imageAssets = [Map1Assets.bat];

  BatEnemy({required Vector2 initialPosition})
      : super(
          initialPosition: initialPosition,
          spritePath: Map1Assets.bat,
          size: Vector2(48, 48),
          velocity: Vector2(0, 180),
          attackPower: 2,
          hitboxShape: InteractableHitboxShape.circle,
        );
}
```

4. 패턴 컨트롤러의 `MapAssets.imageAssets`에 `...BatEnemy.imageAssets`를 넣는다.
5. 스폰 구간에서 `game.add(BatEnemy(...))`를 호출한다.

표시 크기 `size`는 원본 PNG 픽셀 크기와 같을 필요가 없다. 다만 픽셀 아트는 1.5배처럼 소수 배율보다 2배, 3배 같은 정수 배율이 더 선명하다.

### 수집물 이미지 교체

현재 공통 `ScorePickup`을 사용하면 점수 수집물의 이동, 흔들림, 충돌, 사운드와 텍스트 처리를 재사용할 수 있다.

```dart
class StarPickup extends ScorePickup<Map1Game> {
  StarPickup({required Vector2 initialPosition})
      : super(
          initialPosition: initialPosition,
          spritePath: 'pickups/my_pack/star.png',
          scorePlus: 5,
          size: Vector2.all(32),
          velocity: Vector2(0, 140),
        );
}
```

## 7. 플레이어 정지 이미지 적용

`assets/data/catalog/characters.json`의 `skins`에 항목을 추가한다.

```json
{
  "id": "space_ship_blue",
  "name": "Blue Ship",
  "spritePath": "player_skin/space_pack/blue_ship.png",
  "statBonuses": {
    "maxHp": 2,
    "moveSpeed": 15,
    "goldBonusRate": 0,
    "goldBonus": 0,
    "expBonusRate": 0,
    "expBonus": 0
  }
}
```

`spritePath`에는 Flame 경로 규칙에 따라 `assets/images/`를 쓰지 않는다.
카탈로그에 등록하면 `CharacterCatalog` 조회와 Hive 저장/복원이 자동으로 연결된다.

현재 플레이어 렌더링은 코드에서 0.5배 scale을 적용한다. 새 이미지가 지나치게 크거나 작으면 장기적으로는 `PlayerSkin`에 표시 크기 또는 scale 필드를 추가하고 스킨별로 조절하는 것이 좋다.

## 8. 가로 스프라이트시트 애니메이션 적용

현재 프로젝트는 `PlayerSkin.frameWidth`, `frameHeight`, `frameCount`, `stepTime`을 실제 `SpriteAnimationComponent` 생성에 사용한다.

예를 들어 이미지 전체가 192×32이고 32×32 프레임 6개가 가로로 이어져 있다면 다음처럼 등록한다.

```dart
PlayerSkin(
  id: 'animated_ship',
  name: 'Animated Ship',
  spritePath: 'player_skin/space_pack/ship_idle_strip.png',
  frameWidth: 32,
  frameHeight: 32,
  frameCount: 6,
  stepTime: 0.1,
),
```

계산 확인:

```text
전체 너비 = frameWidth × frameCount
192       = 32 × 6
```

이 조건이 맞지 않으면 프레임이 잘리거나 옆 프레임 일부가 같이 보인다. 프레임 사이에 1px 간격이 있는 시트는 이 단순 메타데이터 방식으로 처리하지 않는다.

## 9. 여러 행 또는 간격이 있는 스프라이트시트

여러 행이나 padding/spacing이 있는 경우 `SpriteAnimation.spriteList`로 각 프레임의 사각형을 직접 지정한다.

```dart
final image = await images.load('enemy_skin/my_pack/bat_sheet.png');
final frames = <Sprite>[];

for (var index = 0; index < 4; index++) {
  frames.add(
    Sprite(
      image,
      srcPosition: Vector2(1 + index * 34, 1),
      srcSize: Vector2(32, 32),
    ),
  );
}

final animation = SpriteAnimation.spriteList(
  frames,
  stepTime: 0.12,
  loop: true,
);
```

위 예시는 좌측 padding 1px, 프레임 너비 32px, 프레임 간 간격 2px인 가로 시트를 가정한다. 실제 수치는 에셋 설명서를 따른다.

## 10. 상태별 애니메이션

idle, moving, hit, dead처럼 상태가 여러 개라면 `SpriteAnimationGroupComponent`가 적합하다.

```dart
enum PlayerAnimState { idle, moving, hit }

final component = SpriteAnimationGroupComponent<PlayerAnimState>(
  animations: {
    PlayerAnimState.idle: idleAnimation,
    PlayerAnimState.moving: moveAnimation,
    PlayerAnimState.hit: hitAnimation,
  },
  current: PlayerAnimState.idle,
  size: Vector2.all(48),
);

component.current = PlayerAnimState.moving;
```

현재 `Player`는 단일 정지/반복 애니메이션만 지원한다. 상태별 전환이 필요하면 `_spriteComponent`를 위 그룹 컴포넌트로 바꾸고 입력 방향 또는 피격 메서드에서 `current`를 변경한다.

## 11. 픽셀 아트가 흐릿할 때

앱 시작 전에 Flame의 이미지 필터를 nearest-neighbor 방식으로 설정한다.

```dart
import 'package:flame/flame.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Flame.device.setPortrait();
  // 사용하는 Flame 버전에 맞는 pixel-art 이미지 필터 설정을 적용한다.
}
```

Flame API는 버전에 따라 이미지 필터 설정 위치가 달라질 수 있다. 우선 다음 원칙을 지킨다.

- 원본을 정수 배율로 확대한다.
- `size`를 원본 프레임 비율과 동일하게 유지한다.
- 이미지 편집 단계에서 bilinear 보간으로 확대하지 않는다.
- 서로 다른 PPU(pixel per unit)의 에셋을 한 화면에서 무작정 섞지 않는다.

## 12. 배경 이미지 적용

1. 이미지를 `assets/images/backgrounds/<pack>/`에 넣는다.
2. 맵 에셋 상수의 `backgroundImg`를 변경한다.
3. 해당 맵의 `collectAssets()`에 포함되어 있는지 확인한다.

`BaseStageGame`은 배경을 화면에 cover 방식으로 맞춘다. 세로 게임이므로 세로 비율이 긴 원본이 적합하다. 가로로 넓은 이미지는 양옆 이동 효과에는 유리하지만 확대 과정에서 위아래가 잘릴 수 있다.

배경의 좌우 움직임은 맵 클래스에서 조절한다.

```dart
@override
bool get enableBackgroundMotion => true;

@override
double get backgroundMotionSpeed => 0.6;

@override
double get backgroundMotionAmplitudeFactor => 0.6;
```

## 13. 타일셋과 Tiled 맵

타일셋 PNG만으로는 맵 배치 정보가 없다. itch.io 팩에 `.tmx`, `.tsx`, `.json`이 포함되어 있다면 Tiled Map Editor용 파일일 가능성이 높다.

권장 흐름:

1. Tiled에서 타일 크기와 margin/spacing을 확인한다.
2. 맵을 TMX 또는 JSON으로 저장한다.
3. Flame의 Tiled 연동 패키지를 사용할 경우 관련 의존성을 추가한다.
4. 타일셋 이미지와 맵 데이터 파일을 모두 `pubspec.yaml`에 등록한다.
5. 충돌 레이어, 스폰 포인트, 장식 레이어를 이름으로 분리한다.

현재 프로젝트 배경은 단일 `SpriteComponent` 방식이며 Tiled 로더는 아직 없다. 단순 종스크롤 배경 교체라면 Tiled를 도입할 필요가 없다.

## 14. 히트박스 조정

이미지 전체 크기와 실제 피격 영역을 동일하게 잡으면 투명 여백 때문에 불공정한 충돌이 발생할 수 있다.

- 플레이어 공격 판정: 작은 `PlayerCoreHitbox` 유지
- 수집 판정: 스프라이트 몸체 크기의 `PlayerBodyHitbox`
- 둥근 적: `InteractableHitboxShape.circle`
- 네모난 적: `InteractableHitboxShape.rectangle`

설정 화면의 `충돌 영역 표시`를 켜면 현재 게임의 debug mode가 활성화된다. 새 스프라이트를 적용할 때 실제 이미지와 히트박스 정렬을 확인한 뒤 끈다.

더 정밀한 판정이 필요하면 `InteractableObject`에 hitbox size/offset 옵션을 추가하는 것이 다음 확장 지점이다.

## 15. 프리로드 등록

파일을 `pubspec.yaml`에만 추가해도 Flutter 번들에는 포함되지만, 이 프로젝트의 로딩 진행률과 게임 시작 전 검증에 포함하려면 맵의 `MapAssets`에도 등록해야 한다.

```dart
static const MapAssets assets = MapAssets(
  imageAssets: [
    'enemy_skin/my_pack/bat.png',
  ],
  audioAssets: [
    'effects/bat_hit.mp3',
  ],
);
```

등록 누락 여부는 테스트로 확인할 수 있다.

```powershell
flutter test test/asset_registry_test.dart
```

게임 로더는 실패한 에셋 경로와 함께 오류 화면, 돌아가기, 다시 시도 버튼을 표시한다.

## 16. 적용 후 확인 체크리스트

```text
[ ] 라이선스와 원본 URL을 기록했다.
[ ] 실행에 필요한 파일만 assets에 복사했다.
[ ] 파일 이름을 영문 소문자 형태로 정리했다.
[ ] pubspec.yaml에 파일 또는 디렉터리를 등록했다.
[ ] Flame 코드에서는 assets/images 또는 assets/audio 접두사를 제외했다.
[ ] MapAssets 프리로드 목록에 추가했다.
[ ] 프레임 크기, 개수, 간격을 확인했다.
[ ] 표시 size가 원본 종횡비와 맞는다.
[ ] debug mode에서 히트박스를 확인했다.
[ ] Web/Linux에서도 경로 대소문자가 정확한지 확인했다.
[ ] flutter test와 dart analyze를 통과했다.
[ ] 실제 기기에서 메모리, 로딩 시간, 프레임 드롭을 확인했다.
```

## 17. 자주 발생하는 문제

| 증상 | 주요 원인 | 해결 |
|---|---|---|
| Unable to load asset | pubspec 누락, 잘못된 prefix, 대소문자 불일치 | 실제 경로와 MapAssets를 함께 확인 |
| 스프라이트가 잘림 | frameWidth/frameHeight 오류 | 원본 프레임 픽셀 크기로 수정 |
| 옆 프레임이 같이 보임 | spacing/padding이 있는 시트 | `SpriteAnimation.spriteList` 사용 |
| 이미지가 흐림 | 소수 배율 또는 선형 보간 | 정수 배율, pixel-art 필터 적용 |
| 충돌이 이미지보다 큼 | 투명 여백 또는 기본 hitbox | 디버그 표시 후 크기/offset 조정 |
| 애니메이션 속도가 이상함 | `stepTime`을 전체 재생 시간으로 오해 | `stepTime`은 프레임 한 장의 시간 |
| 로딩 진행률에 안 잡힘 | MapAssets 등록 누락 | 맵/오브젝트 정적 assets 목록에 추가 |
| Windows에서만 동작 | 파일명 대소문자 불일치 | 코드와 파일명을 완전히 동일하게 수정 |
