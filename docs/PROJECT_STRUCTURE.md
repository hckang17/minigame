# Flutter Flame 2D 종스크롤 게임 구조 및 기능 정리

> 기준: 2026-07-21 현재 저장소의 `lib/`, `assets/`, `pubspec.yaml` 정적 분석 결과  
> 범위: 실제 앱에서 참조되는 코드 중심. `unuse_sourcecode/`는 미사용 보관 코드로 별도 표기한다.

## 1. 프로젝트 개요

이 프로젝트는 Flutter가 앱 화면, 내비게이션, HUD, 설정 및 영속 상태를 담당하고 Flame이 실시간 게임 루프, 컴포넌트, 충돌 판정과 입력을 담당하는 2D 종스크롤 회피/수집 게임이다.

현재 플레이의 핵심은 다음과 같다.

- 위쪽에서 내려오는 적을 피한다.
- `SugarCream` 수집물을 획득해 점수를 올린다.
- 적과 플레이어의 코어 히트박스가 충돌하면 HP가 감소한다.
- HP가 0이 되면 게임 오버가 되고 생존 시간 기반 골드와 경험치를 받는다.
- 맵마다 시간 구간별 스폰 패턴과 BGM을 다르게 구성한다.
- 장착 스킨이 HP, 이동 속도, 보상 수치에 보너스를 준다.
- 사용자 데이터와 음량 설정을 Hive에 저장한다.

사용 기술은 Flutter, Flame 1.22, Riverpod 2.6, Flame Audio, ScreenUtil, Hive/Hive Flutter, Path Provider이다. 플랫폼 기본 프로젝트는 Android, iOS, Web, Windows, macOS, Linux를 포함한다.

## 2. 전체 구조

```text
Flutter 앱 계층
main.dart
  ├─ Hive 및 오디오 초기화
  ├─ ProviderScope / ScreenUtilInit
  └─ AppRouter
       ├─ LandingPage
       ├─ MainPage ── SettingPage
       └─ GameLoadingPage
            └─ GamePage
                 ├─ Flutter HUD / Overlay
                 └─ GameWidget<BaseStageGame>
                      └─ Map1Game 또는 Map2Game
                           ├─ Player + PlayerInputController
                           ├─ PatternController
                           ├─ Enemy / SugarCream
                           └─ CollisionDetection

상태 및 저장 계층
Riverpod Provider
  ├─ SettingDataNotifier ── HiveService
  └─ UserDataNotifier    ── HiveService
```

Flutter와 Flame 사이의 실시간 값 전달에는 `ValueNotifier`가 사용된다. 게임은 경과 시간, 점수, HP, 게임 오버 여부를 노출하고 Flutter HUD는 `ValueListenableBuilder`로 이를 구독한다.

## 3. 디렉터리별 역할

```text
lib/
├─ main.dart                       앱 초기화 및 루트 위젯
├─ router/
│  └─ app_router.dart              이름 기반 화면 라우팅
├─ model/                          사용자/설정/능력치 데이터 모델
├─ provider/                       Riverpod 상태 관리 및 Hive 저장 연결
├─ services/                       Hive 저장 서비스
├─ presenter/
│  ├─ page/                        Flutter 화면
│  └─ widget/                      HUD, 오버레이, 텍스트 효과
└─ source/                         Flame 게임 코드
   ├─ player.dart                  공통 플레이어
   ├─ player_controller.dart       마우스/터치 입력
   ├─ player_hitbox.dart           코어/몸체 히트박스
   ├─ interactable_object.dart     이동 오브젝트 기반 클래스
   ├─ enemy.dart                   공통 적 기반 클래스
   └─ maps/
      ├─ map_base.dart             맵 공통 게임 인터페이스/배경
      ├─ map_definition.dart       맵 메타데이터
      ├─ map_register.dart         맵 레지스트리 및 팩토리
      ├─ map_common_assets.dart    공통 에셋 묶음
      ├─ map1/                     Easy 맵과 패턴/오브젝트
      └─ map2/                     Normal 맵과 패턴/오브젝트

assets/
├─ audio/bgm/                      맵/대기실 BGM
├─ audio/effects/                  충돌, 수집, 시작, 종료 효과음
└─ images/                         플레이어, 적, 수집물, UI, 배경

unuse_sourcecode/                  모두 주석 처리된 이전 예제 코드
```

아이템과 캐릭터 데이터는 `assets/data/catalog/`의 JSON에서 관리하며,
능력 동작 모델은 `lib/model/ability/`에 역할별로 분리되어 있다.

## 4. 앱 시작과 화면 이동

### 초기화

`main.dart`의 실행 순서는 다음과 같다.

1. Flutter 바인딩을 초기화한다.
2. `HiveService.initHive()`로 `mygame` 박스를 연다.
3. Android 오디오 컨텍스트를 게임 음악 용도로 설정한다.
4. Flame BGM 기능을 초기화한다.
5. `ProviderScope` 아래에서 앱을 실행한다.
6. `ScreenUtilInit`은 400×900 디자인 크기를 기준으로 반응형 단위를 제공한다.

### 라우트

| 경로 | 화면 | 역할 |
|---|---|---|
| `/` | `LandingPage` | `TAP TO START` 버튼 표시 |
| `/main` | `MainPage` | 사용자 재화, 맵 선택, 스킨 테스트, 설정 진입 |
| `/setting` | `SettingPage` | BGM/SFX 음량 조절 |
| `/game` | `GameLoadingPage` | `mapCode`에 맞는 에셋 프리로드 후 게임 진입 |

맵 선택 이후의 실제 흐름은 다음과 같다.

```text
MainPage
  → /game + mapCode
  → MapRegistry.of(mapCode)
  → 맵 전용 에셋 + 공통 에셋 프리로드
  → GamePage로 교체
  → 규칙 문구 타이핑 애니메이션
  → 3초 대기 및 시작 효과음
  → game.startStage()
  → 타이머와 스폰 패턴 시작
```

`MainPage`는 대기실 BGM을 재생하고, 설정에서 돌아오거나 게임 화면이 pop된 뒤에도 BGM을 다시 시작한다.

## 5. Flame 게임 계층

### `BaseStageGame`

모든 맵 게임의 공통 계약이다. 다음 값을 Flutter HUD에 공개한다.

- `elapsedTime`: 생존 시간
- `score`: 획득 점수
- `playerHpRatio`: 0.0~1.0 HP 비율
- `playerCurrentHp`, `playerMaxHp`: 실제 HP 숫자
- `isGameOverNotifier`: 게임 오버 여부
- `bonusGold`, `bonusExp`: 보너스 값용 인터페이스
- `playerAbility`: 최종 적용된 플레이어 능력치

또한 배경 이미지를 화면에 `cover` 방식으로 맞추고, 설정된 맵에서는 사인 곡선으로 배경을 좌우 이동시킨다. `startStage()` 호출 전까지 맵별 타이머와 스폰 패턴은 진행하지 않는다.

### `MapDefinition`과 `MapRegistry`

`MapDefinition`은 맵 코드, 표시 이름, 규칙 문구, 썸네일/설명, 에셋 목록, 게임 생성 함수를 묶는다. `MapRegistry`가 코드로 맵을 조회한다.

| 코드 | 생성 게임 | 현재 UI 노출 | 비고 |
|---|---|---|---|
| `map1` | `Map1Game` | 예 | Easy 용도 |
| `map2` | `Map2Game` | 예 | Normal 용도 |
| `map3` | `Map2Game` | 아니요 | Hard 메타데이터만 있고 실제 구현은 Map2 재사용 |

썸네일 경로와 맵 설명은 현재 플레이스홀더 값이며 메인 화면에서 사용되지 않는다.

### 맵 게임의 공통 생명주기

`Map1Game`과 `Map2Game`은 구조가 거의 같다.

1. 맵 BGM을 시작한다.
2. 충돌음과 아이템 획득음을 `AudioPool`로 준비한다.
3. 저장된 장착 스킨으로 맵 전용 플레이어를 생성한다.
4. 최종 능력치와 HP Notifier를 초기화한다.
5. 입력 컨트롤러와 패턴 컨트롤러를 만든다.
6. 스테이지가 시작되면 매 프레임 경과 시간을 누적하고 패턴을 갱신한다.
7. 적 충돌로 HP가 0이 되면 플레이어를 제거하고 BGM을 멈추며 종료 효과음을 재생한다.
8. `isGameOverNotifier`가 바뀌면 Flutter의 `GameOverOverlay`가 나타난다.
9. 게임 제거 시 오디오 풀을 해제한다.

두 맵 모두 같은 배경 이미지를 사용하며 배경 이동 속도는 0.6, 최대 가로 여유 공간의 60% 범위로 흔들린다.

## 6. 플레이어, 입력, 충돌

### 플레이어와 능력치

`Player`는 작은 원형 코어를 기준으로 하는 `CircleComponent`다. 카탈로그의
기본 능력치, 장착 스킨 보정, 아이템 보정을 합쳐 최종 `AbilityStats`를 만든다.

```text
최종 능력치 = 맵 전용 기본 능력치 + 스킨 statBonuses + 아이템 AbilityStats
```

Map1/Map2의 기본 능력치는 HP 10, 이동 속도 260이다. 스킨 데이터는 다음과 같다.

| 스킨 ID | 이미지 | 주요 보너스 |
|---|---|---|
| `default` | 오른쪽 방향 이미지 | HP +5 |
| `test_skin` | 왼쪽 방향 이미지 | HP -5, Gold +100/+30%, EXP +20/+30% |
| `HPMaxSkin` | 오른쪽 방향 이미지 | HP +20, 속도 +10, Gold +100/+30%, EXP +20/+30% |

스프라이트 로드에 실패하면 청록색 원으로 대체한다. 현재 스프라이트는 0.5배로 표시되며, 맵 전용 플레이어가 화면 바깥으로 나가지 않도록 매 프레임 좌표를 제한한다.

### 입력

- Web: 마우스 hover 위치로 플레이어를 즉시 이동한다.
- Mobile/기타 터치 환경: 드래그 시작 위치와 플레이어 시작 위치의 차이만큼 이동한다.
- 키보드: `Player`에 방향키/WASD 처리가 구현되어 있으나 Map1/Map2 플레이어가 `enableAutoMove = false`로 설정되므로 현재 실제 이동에는 반영되지 않는다.
- 게임 오버 뒤에는 마우스/드래그 입력을 무시한다.

### 이중 히트박스

플레이어는 목적이 다른 두 히트박스를 가진다.

- `PlayerCoreHitbox`: 반지름 5의 작은 원. 적 공격 판정용이다.
- `PlayerBodyHitbox`: 스프라이트 크기의 사각형. 수집물 등 상호작용용이다.

적이 코어에 닿으면 맵 전용 `Enemy.onHitPlayerCore()`가 HP 감소, 충돌음, `HP - N` 플로팅 텍스트, 적 제거를 수행한다. 몸체와 적의 충돌 콜백은 존재하지만 현재 별도 효과가 없다.

`InteractableObject`는 속도 기반 이동, 스프라이트/애니메이션/대체 원형 렌더링, 원형 또는 사각형 히트박스를 공통 제공한다. 화면 밖 오브젝트 제거는 맵 전용 Enemy 및 SugarCream에서 처리한다.

## 7. 맵별 패턴

### Map 1

Map1은 Candy E1, Candy E2, Cookie E1과 SugarCream을 사용한다. SugarCream은 기본적으로 0.2초마다 한 개씩 생성된다.

| 시간 | 패턴 |
|---|---|
| 0~18초 | 0.3초 간격으로 Candy E1과 크기가 무작위인 Cookie E1을 함께 생성 |
| 18~24초 | 적 생성 휴식, SugarCream은 계속 생성 |
| 24~43초 | Candy E1에 좌/우 속도 ±30 추가, Cookie E1 생성 |
| 43~59초 | Candy E1, Cookie E1, 빠른 Candy E2 생성 |
| 59~64초 | 적 생성 중지, SugarCream 간격을 0.03초로 단축 |
| 64초 이후 | 세 종류 적에 무작위 가로 속도(-60, -20, 20, 60) 적용 |

적 특성은 다음과 같다.

- Candy E1: 원형 히트박스, 회전, 기본 공격력 1
- Candy E2: 원형 히트박스, 회전, 더 빠른 낙하, 기본 공격력 2
- Cookie E1: 사각형 히트박스, 크기와 초기 각도가 무작위, 기본 공격력 3

### Map 2

Map2의 현재 적 스폰은 Cookie E1만 활성화되어 있다. SugarCream은 게임 전체에서 0.2초마다 생성된다.

| 시간 | 패턴 |
|---|---|
| 0~10초 | 1초마다 무작위 X 위치에 큰 Cookie E1 생성 |
| 10~20초 | 화면 가로를 6등분한 위치에 한 번만 웨이브 생성 |
| 20초 이후 | 0.6초마다 화면 너비 20%/80% 지점에서 번갈아 생성 |

패턴 코드에는 Candy 선택용 분기 흔적이 있지만 해당 case는 주석 처리되어 현재는 실행되지 않는다.

### 수집물

두 맵의 `SugarCream`은 아래로 이동하면서 약 ±30도로 흔들린다. 플레이어와 충돌하면 의도상 다음을 수행한다.

- 점수 +1
- 아이템 획득음 재생
- `SUGAR +1` 플로팅 텍스트 표시
- 자신을 게임에서 제거

## 8. Flutter HUD와 오버레이

`GamePage`는 Flame 캔버스 위에 Flutter 위젯을 `Stack`으로 배치한다.

- 상단 바: 닉네임, 골드, 다이아몬드, 맵 이름, Pause 버튼
- 게임 영역 상단: 경과 시간과 6자리 점수
- 하단 바: 현재 HP/최대 HP와 비율 바, 피격 시 짧은 붉은 플래시
- 규칙 오버레이: 정보판 이미지 위에 맵 규칙을 60ms마다 한 글자씩 표시
- 게임 오버 오버레이: 생존 시간, 점수, 골드/경험치 보상, 홈 버튼
- Flame 텍스트 효과: 피해, 점수, HP 증가용 텍스트가 위로 떠오른 뒤 약 0.8초 후 제거

Pause 버튼은 현재 `pauseEngine()`만 호출하며 재개 버튼이나 일시정지 메뉴는 아직 없다.

## 9. 상태 관리와 저장

### 설정

`SettingDataNotifier`는 BGM/SFX 음량을 0.0~1.0으로 제한하고 변경할 때마다 Hive의 `setting_data` 키에 JSON 문자열로 저장한다. 기본값은 각각 0.5다.

`isDebugMode` 필드도 모델에 있으나 현재 UI, 직렬화, 실제 게임 로직에는 연결되지 않았다.

### 사용자 데이터

`UserDataNotifier`는 다음 값을 관리하고 변경 즉시 Hive의 `user_data` 키로 저장한다.

- 닉네임
- 골드
- 다이아몬드
- 경험치
- 장착 플레이어 스킨 ID

기본값은 닉네임 `Test01`, 골드 10,000, 다이아몬드 5,000, 경험치 0, 기본 스킨이다. 저장된 스킨 ID를 찾을 수 없으면 기본 스킨을 사용한다.

### 게임 오버 보상

`GameOverOverlay`가 처음 나타난 뒤 한 번만 보상을 계산하고 사용자 데이터에 더한다.

```text
기본 골드 = 생존한 정수 초 × 100
기본 EXP  = 생존한 정수 초 × 10

최종 골드 = max(0, ((기본 골드 + 고정 골드 보너스) × (1 + 비율 보너스)).toInt())
최종 EXP  = max(0, ((기본 EXP + 고정 EXP 보너스) × (1 + 비율 보너스)).toInt())
```

현재 점수는 보상 계산에 사용되지 않는다. `services/calculate_reward.dart`는 비어 있고 보상 계산이 오버레이 내부에 구현되어 있다.

## 10. 에셋 관리 방식

Flame 경로는 `assets/` 접두사를 생략한다. 예를 들어 코드의 `bgm/bgm_1.mp3`는 실제 파일 `assets/audio/bgm/bgm_1.mp3`를 의미하며, Flame Audio의 기본 prefix가 `assets/audio/`, Flame Images의 기본 prefix가 `assets/images/`이기 때문이다.

맵별 에셋은 다음 순서로 수집된다.

```text
맵 기본 에셋
  + PatternController가 참조하는 Enemy/Item 에셋
  + GameCommonAssets
  → 중복 제거
  → GameLoadingPage에서 순차 프리로드
```

Map1은 `bgm_1.mp3`, Map2는 `bgm_3.mp3`, 메인 화면은 `waitroom.mp3`를 사용한다. `bgm_2.mp3`와 일부 crash 효과음은 pubspec에는 등록되어 있지만 현재 활성 코드에서는 사용되지 않는다.

## 11. 현재 구현 상태와 주의점

정적 분석은 `dart analyze lib` 기준 컴파일 오류 없이 완료되었으며, 사용하지 않는 import/변수, `print` 사용, deprecated `withOpacity`, 네이밍 등 경고·정보 132건이 보고된다. 자동 테스트 코드는 현재 없다.

실행 또는 확장 전에 확인할 핵심 항목은 다음과 같다.

1. **게임 로딩을 막을 수 있는 누락 에셋**  
   `GameCommonAssets`가 `effects/gameover.mp3`를 프리로드하지만 실제 파일과 `pubspec.yaml` 등록이 없다. 맵 자체는 게임 오버 시 `effects/timeout.mp3`를 사용하므로 공통 목록을 수정하지 않으면 게임 로딩 단계에서 예외가 날 수 있다.

2. **Pause에서 복귀할 방법이 없음**  
   Pause 버튼은 엔진을 멈추기만 하고 재개 UI를 띄우지 않는다.

3. **Map3는 독립 구현이 아님**  
   레지스트리에는 존재하지만 메인 화면 선택 버튼이 없고 Map2 게임/에셋을 그대로 생성한다.

4. **키보드 이동이 비활성 상태**  
   공통 키보드 코드는 있으나 두 맵 플레이어 모두 자동 이동을 꺼서 방향키/WASD가 적용되지 않는다.

5. **보너스 Notifier가 임시 구현**  
   Map1/Map2의 `bonusGold`, `bonusExp` getter는 호출할 때마다 새 `ValueNotifier(0)`을 반환하고 실제 UI/보상 흐름에서 사용되지 않는다.

6. **설정의 debug 필드는 보존되지 않음**  
   `Setting.copyWith()`에서 값을 전달하지 않으면 기존 값이 아니라 `false`로 돌아가며 Hive JSON에도 포함되지 않는다.

7. **수집 충돌 경로 점검 필요**  
   플레이어 몸체 히트박스는 `InteractableObject` 충돌을 감지하지만 픽업 처리가 비어 있고, SugarCream 쪽은 충돌 상대가 맵 전용 Player일 때만 획득 처리한다. Flame의 자식 히트박스 콜백 전달 결과가 기대한 타입인지 실제 플레이 테스트로 확인할 필요가 있다.

8. **중복 코드가 많음**  
   Map1/Map2의 게임, 플레이어, 적, SugarCream 구현이 대부분 복제되어 있어 공통 수정 누락 위험이 있다.

9. **빈 도메인 파일과 플레이스홀더가 존재함**  
   아이템/보상 서비스/별도 게임오버 페이지는 아직 구현되지 않았고 맵 썸네일과 설명도 임시 값이다.

10. **텍스트 인코딩 확인 필요**  
    소스의 한국어 문자열과 주석 자체는 UTF-8로 읽히지만, 콘솔이나 편집기 인코딩 설정에 따라 깨져 보일 수 있다. 저장 시 UTF-8을 유지해야 한다.

## 12. 새 맵 또는 오브젝트 추가 지점

### 새 맵

1. `BaseStageGame`을 구현하는 맵 게임 클래스를 만든다.
2. 맵 전용 에셋 상수와 `collectAssets()`를 만든다.
3. 시간 기반 `PatternController`를 구현한다.
4. `MapRegistry`에 `MapDefinition`과 게임 팩토리를 등록한다.
5. 메인 화면에 해당 `mapCode`를 넘기는 진입 UI를 추가한다.
6. 모든 에셋을 `pubspec.yaml`에도 등록한다.

### 새 적

1. 맵 전용 Enemy를 상속한다.
2. 스프라이트, 크기, 속도, 공격력, 히트박스 모양을 정의한다.
3. 필요하면 `update()`로 회전이나 궤적을 추가한다.
4. 정적 에셋 목록을 패턴 컨트롤러의 `assets`에 합친다.
5. 원하는 시간 구간에서 생성한다.

### 새 수집물

`InteractableObject`를 상속하고 충돌 시 점수/HP/재화 등 효과를 적용한다. 현재 분리된 `PlayerBodyHitbox`를 이용해 공격 판정과 수집 판정을 독립적으로 유지하는 것이 기존 설계와 맞는다.
