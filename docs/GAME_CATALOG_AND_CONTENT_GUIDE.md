# 게임 카탈로그·아이템·캐릭터·스킨 구조 가이드

이 문서는 현재 구현된 코드를 기준으로 다음 내용을 설명한다.

- 아이템 종류와 사용자 보유 아이템의 차이
- 캐릭터 기본 능력치와 스킨 구조
- 아이템 옵션의 패시브 합산 및 조건부 발동 방식
- JSON 카탈로그가 Dart 런타임 모델로 변환되는 과정
- 신규 아이템, 아이템 옵션, 캐릭터 능력치 프로필, 스킨 추가 방법
- 완전히 새로운 능력치나 발동 조건을 추가할 때 수정할 코드

카탈로그 JSON의 개별 키 정의는
`assets/data/catalog/KEYS.md`도 함께 참고한다.

---

## 1. 전체 구조 요약

현재 구조는 시스템의 정적 데이터와 사용자의 동적 데이터를 분리한다.

```text
assets/data/catalog/*.json
        │
        ▼
CatalogService.initialize()
        │
        ├─ ItemAbilityCatalog
        ├─ ItemCatalog
        ├─ CharacterCatalog
        └─ InitialInventoryCatalog
                 │
                 ▼
              UserData
        ┌────────┴────────┐
        │                 │
    OwnedItem         Equipments
 사용자별 상태       스킨/장착 슬롯
        │
        ▼
ItemEffectRuntime
        │
        ▼
AbilityStats
        │
        ├─ Player 최종 수치
        ├─ 메인화면 능력치 요약
        └─ 골드/경험치 보상 계산
```

### 정적 데이터

앱을 설치한 모든 사용자에게 동일하다.

- 시스템에 존재하는 아이템 종류
- 아이템 옵션의 종류와 수치
- 캐릭터 기본 능력치 프로필
- 스킨과 스킨 보정치
- 신규 사용자 최초 지급 목록

### 동적 데이터

사용자마다 다르며 Hive에 저장된다.

- 보유 아이템 인스턴스
- 아이템 획득 시각
- 기간제 만료 시각
- 횟수제 잔여 횟수
- 장착 아이템 슬롯
- 장착 스킨
- 골드, 다이아, 경험치

---

## 2. 주요 파일

### JSON 카탈로그

| 파일 | 역할 |
|---|---|
| `assets/data/catalog/items.json` | 시스템 아이템 종류 |
| `assets/data/catalog/item_abilities.json` | 아이템이 ID로 참조하는 옵션 |
| `assets/data/catalog/characters.json` | 기본 능력치 프로필과 스킨 |
| `assets/data/catalog/initial_inventory.json` | 신규 사용자 최초 지급 |
| `assets/data/catalog/KEYS.md` | JSON 키 설명 |

### Dart 모델과 서비스

| 파일 | 역할 |
|---|---|
| `lib/services/catalog_service.dart` | JSON 로딩과 초기화 순서 관리 |
| `lib/model/item.dart` | 아이템 정의, 런타임 아이템, 사용자 보유 아이템 |
| `lib/model/character_catalog.dart` | 능력치 프로필과 스킨 ID 조회 |
| `lib/model/skin.dart` | 스킨 런타임 모델 |
| `lib/model/user_data.dart` | 사용자 인벤토리와 장착 상태 |
| `lib/provider/user_data_provider.dart` | 지급, 장착, 해제, 횟수 차감 및 저장 |
| `lib/services/item_effect_engine.dart` | 패시브 합산과 조건부 효과 처리 |
| `lib/services/calculate_reward.dart` | 골드와 경험치 최종 보상 계산 |

### 능력 모델 폴더

| 파일 | 역할 |
|---|---|
| `lib/model/ability/ability_stats.dart` | 모든 최종 수치를 담는 공통 값 객체 |
| `lib/model/ability/item_stat.dart` | 아이템 효과가 변경하는 능력치 종류 |
| `lib/model/ability/item_trigger.dart` | 패시브와 조건부 발동 조건 |
| `lib/model/ability/item_ability.dart` | 아이템 옵션의 공통 추상 클래스 |
| `lib/model/ability/passive_item_ability.dart` | 항상 적용되는 옵션 |
| `lib/model/ability/conditional_item_ability.dart` | 조건부 옵션 |
| `lib/model/ability/item_ability_catalog.dart` | 옵션 JSON 파싱과 ID 조회 |
| `lib/model/ability/ability.dart` | 위 파일들을 한 번에 export하는 배럴 파일 |

옵션 수치 하나마다 Dart 파일을 만들지는 않는다.
`exp_rate_20`, `exp_rate_30` 같은 개별 데이터는 JSON에 선언하고,
둘 다 동일한 `PassiveItemAbility` 동작을 재사용한다.

---

## 3. 카탈로그 초기화 과정

`lib/main.dart`는 화면을 생성하기 전에 다음 순서로 초기화한다.

```dart
WidgetsFlutterBinding.ensureInitialized();
await CatalogService.initialize();
await HiveService.initHive();
```

카탈로그가 먼저 로딩되어야 사용자 저장 데이터의 `itemId`, `characterId`,
`skinId`를 실제 객체로 복원할 수 있다.

`CatalogService`의 로딩 순서는 다음과 같다.

```text
1. item_abilities.json
2. items.json
3. characters.json
4. initial_inventory.json
```

옵션을 먼저 읽는 이유는 `items.json`의 `mainAbilityId`와
`secondaryAbilityIds`가 실제 옵션 ID인지 즉시 검증하기 위해서다.

모든 카탈로그는 현재 `schemaVersion: 1`만 지원한다. 다른 버전이 들어오면
앱 시작 단계에서 `FormatException`을 발생시킨다.

---

## 4. 아이템 구조

현재 아이템에는 세 가지 계층이 있다.

```text
ItemDefinition → GameItem → OwnedItem
```

### 4.1 `ItemDefinition`

`items.json` 한 행을 그대로 표현하는 시스템 정의다.

포함하는 정보:

- 영구 아이템 ID
- 이름과 설명
- 아이콘 키와 에셋 경로
- 등급
- 주능력 ID
- 보조능력 ID 목록
- 장착 충돌 ID와 배타 그룹
- 태그
- 활성화 여부
- 정렬 순서

포함하지 않는 정보:

- 사용자 획득 시각
- 사용기간
- 남은 사용 횟수
- 장착 여부
- 사용자 보유 수량

### 4.2 `GameItem`

`ItemDefinition`의 옵션 ID를 `ItemAbilityCatalog`에서 찾아 실제
`ItemAbility` 객체와 결합한 런타임 객체다.

```text
mainAbilityId
    └─ ItemAbilityCatalog.of(id)

secondaryAbilityIds
    └─ 각 ID를 ItemAbilityCatalog.of(id)로 변환
```

`ItemCatalog.of(itemId)`를 호출할 때 새 `GameItem`이 생성되지만,
내부의 옵션 원본은 카탈로그 객체를 재사용한다.

### 4.3 `OwnedItem`

사용자가 실제로 보유한 개별 인스턴스다.

```json
{
  "instanceId": "itm_01J8XK4H5TY7P9D3N2M6ABCD",
  "itemId": "wisdom_badge",
  "usageType": "countLimited",
  "acquiredAt": "2026-07-24T10:00:00.000Z",
  "usesRemaining": 3
}
```

같은 `itemId`라도 서로 다른 `instanceId`, 사용기간과 잔여 횟수를 가질 수
있다.

지원하는 사용 형태:

| 값 | 필요한 상태 |
|---|---|
| `unlimited` | 추가 상태 없음 |
| `timeLimited` | `expiresAt` |
| `countLimited` | `usesRemaining` |

기존 저장 데이터에 `usageType`이 없으면 다음 순서로 자동 추론한다.

```text
expiresAt 존재       → timeLimited
usesRemaining 존재   → countLimited
둘 다 없음           → unlimited
```

---

## 5. 사용자 인벤토리와 장착 구조

`UserData`는 다음 세 종류의 사용자 보유 인스턴스를 관리한다.

```text
inventory  → List<OwnedItem>       / itm_ ULID
characters → List<OwnedCharacter>  / chr_ ULID
skins      → List<OwnedSkin>       / skn_ ULID
```

장착 슬롯은 아이템 종류 ID가 아니라 `OwnedItem.instanceId`를 저장한다.

```json
{
  "itemSlots": [
    "itm_01J8XK4H5TY7P9D3N2M6ABCD",
    "itm_01J8XK4H5TY7P9D3N2M6ABCE",
    null,
    null
  ],
  "characterInstanceId": "chr_01J8XK4H5TY7P9D3N2M6ABCF",
  "skinInstanceId": "skn_01J8XK4H5TY7P9D3N2M6ABCG"
}
```

따라서 같은 종류의 아이템을 여러 개 보유하더라도 특정 인스턴스를 정확히
장착할 수 있다.

### 장착 검증

`ItemLoadout.validateEquip()`이 다음을 검사한다.

1. 기간이나 횟수가 만료되지 않았는가
2. 같은 인스턴스가 이미 장착 중이지 않은가
3. 장착 수가 4개 미만인가
4. `conflictingItemIds`에 의해 직접 충돌하지 않는가
5. 동일한 `exclusiveGroup`에 속하지 않는가

### 아이템 지급

`UserDataNotifier.grantItem()`은 `itemId`를 카탈로그에서 확인하고
새 `OwnedItem`을 생성한다.

```dart
grantItem(
  itemId: 'wisdom_badge',
  usageType: ItemUsageType.countLimited,
  maxUses: 5,
);
```

`enabled: false`인 아이템은 새로 지급할 수 없다. 이미 보유한 아이템은
카탈로그에서 완전히 삭제되지 않는 한 저장 데이터에서 복원된다.

### 횟수 차감

스테이지 입장 시 `consumeEquippedItemUses()`가 장착된 횟수제 아이템을
1회 차감한다. 잔여 횟수가 0이 된 아이템은 장착 슬롯에서 자동 해제된다.

### 최초 인벤토리

신규 사용자의 보유 아이템·캐릭터·스킨은 `initial_inventory.json`에서
생성한다. 인스턴스 ID는 JSON에 고정하지 않고 지급 시점에 각각 `itm_`,
`chr_`, `skn_` ULID로 생성한다.

`Equipments.initial()`은 최초 지급 목록에서 기본 캐릭터와 기본 스킨을 찾고,
`wisdom_badge`와 `guardian_core`의 실제 아이템 ULID를 찾아 최초 슬롯에
연결한다.

---

## 6. 캐릭터 구조

### 캐릭터 정의와 능력치 프로필

`CharacterDefinition`은 사용자가 획득할 수 있는 캐릭터 종류이며,
`OwnedCharacter`는 사용자가 실제로 획득한 `chr_` ULID 인스턴스다.

`characters.json`의 `statProfiles`는 캐릭터 객체가 아니라 캐릭터가 참조하는
기본 능력치 묶음이다.

```json
{
  "id": "map1_player",
  "maxHp": 10,
  "moveSpeed": 260,
  "goldBonusRate": 0,
  "goldBonus": 0,
  "expBonusRate": 0,
  "expBonus": 0
}
```

기본 캐릭터는 다음처럼 프로필을 연결한다.

```json
{
  "id": "starter_character",
  "name": "기본 캐릭터",
  "statProfileId": "main_character",
  "stageStatProfileIds": {
    "map1": "map1_player",
    "map2": "map2_player",
    "map3": "map3_player"
  },
  "enabled": true
}
```

현재 프로필 사용처:

| 프로필 ID | 사용처 |
|---|---|
| `main_character` | 메인화면 능력치 요약과 기본값 |
| `map1_player` | Map 1의 플레이어 기본 능력치 |
| `map2_player` | Map 2의 플레이어 기본 능력치 |
| `map3_player` | Map 3의 플레이어 기본 능력치 |

장착한 캐릭터가 맵 코드에 맞는 프로필을 선택한다.

```dart
userData.characterStatsForStage('map1')
```

### `AbilityStats`

캐릭터 기본 수치, 스킨 보정, 아이템 보정 결과는 모두 동일한
`AbilityStats`를 사용한다.

```text
maxHp
moveSpeed
goldBonusRate
goldBonus
expBonusRate
expBonus
```

`AbilityStats.add()`는 각 필드를 단순 합산하여 새로운 불변 객체를 반환한다.

---

## 7. 스킨 구조

스킨은 `characters.json`의 `skins`에 정의한다.

```json
{
  "id": "default",
  "name": "기본 스킨",
  "spritePath": "player_skin/default_skin/right_direction.png",
  "statBonuses": {
    "maxHp": 5,
    "moveSpeed": 0,
    "goldBonusRate": 0,
    "goldBonus": 0,
    "expBonusRate": 0,
    "expBonus": 0
  }
}
```

`PlayerSkin`은 다음을 보관한다.

- 스킨 ID
- 이름
- Flame 이미지 경로
- `AbilityStats statBonuses`
- 선택적인 스프라이트시트 프레임 정보

애니메이션 스킨은 다음 필드를 추가한다.

```json
{
  "frameWidth": 32,
  "frameHeight": 32,
  "frameCount": 6,
  "stepTime": 0.1
}
```

`spritePath`는 Flame 이미지 캐시 기준 경로이므로 `assets/images/` 접두어를
작성하지 않는다.

메인화면 스킨 전환 UI는 `CharacterCatalog.skins` 전체를 순회하므로 JSON에
스킨을 추가하면 목록에 자동으로 포함된다.

---

## 8. 최종 능력치 반영 방식

### 8.1 플레이어 생성 전 아이템 패시브 계산

맵 로딩 시 다음 순서로 처리한다.

```text
UserData.equippedItems
        │
        ▼
ItemEffectRuntime
        │
        ▼
passiveAbility: AbilityStats
        │
        ▼
MapNPlayer 생성
```

만료되었거나 잔여 횟수가 0인 아이템은 효과 계산에서 제외된다.

### 8.2 플레이어 최종 수치

`Player`의 최종 수치는 다음 식으로 계산한다.

```text
맵 기본 statProfile
+ 아이템 패시브 AbilityStats
+ 스킨 statBonuses
= Player.stats
```

예:

```text
Map 1 기본 HP         10
기본 스킨 HP           5
수호자의 코어 HP       3
-------------------------
최종 HP               18
```

### 8.3 메인화면 능력치 요약

메인화면은 맵별 프로필이 아니라 `defaultStatProfileId`가 가리키는
`main_character`를 사용한다.

표시는 다음처럼 분리한다.

```text
캐릭터 기본값 + 스킨 보정 | 아이템 추가분
```

예:

```text
체력 8 + 3
```

여기서 8은 `main_character.maxHp + skin.statBonuses.maxHp`, 3은 장착
아이템 패시브의 `maxHp`다.

조건부 옵션은 능력치 요약에 합산하지 않고 “더보기”에서 별도로 표시한다.

### 8.4 패시브 아이템 옵션

`trigger.type`이 `always`이면 `PassiveItemAbility`로 생성된다.

`ItemEffectRuntime.passiveAbility`는 장착 아이템의 패시브 옵션을 순회해
다음처럼 `AbilityStats`에 더한다.

| `stat` | 반영 필드 |
|---|---|
| `maxHp` | `AbilityStats.maxHp` |
| `moveSpeed` | `AbilityStats.moveSpeed` |
| `goldFlat` | `AbilityStats.goldBonus` |
| `expFlat` | `AbilityStats.expBonus` |
| `goldRate` | `AbilityStats.goldBonusRate` |
| `expRate` | `AbilityStats.expBonusRate` |
| `heal` | 패시브 합산에서 제외 |

현재 효과 엔진은 패시브 옵션을 모두 단순 합산한다.

```text
EXP +20% 아이템 3개
= 0.20 + 0.20 + 0.20
= 0.60
```

중요: JSON의 `stackRule`은 현재 파싱되어 객체에 저장되지만,
`ItemEffectRuntime`은 아직 `multiply`, `max`, `unique`를 별도로 처리하지
않는다. 지금 실제 동작은 모두 단순 가산이다. 새로운 합산 규칙을 사용하려면
효과 엔진의 집계 로직과 테스트를 먼저 확장해야 한다.

### 8.5 조건부 옵션

현재 지원하는 트리거:

| 트리거 | 평가 시점 |
|---|---|
| `hpBelow` | 플레이어가 피해를 받은 직후 |
| `survivalTimeAtLeast` | 최종 보상 계산 시 |
| `scoreAtLeast` | 최종 보상 계산 시 |
| `always` | 게임 시작 시 패시브 합산 |

HP 조건부 `heal`은 즉시 회복량으로 반환된다.

HP 조건부 골드·EXP 효과는 발동 상태를 기록했다가 최종 보상에 적용한다.

HP 조건부 효과는 아이템 인스턴스와 옵션 순번 조합을 키로 사용하여
`maxActivations`를 관리한다.

현재 생존시간과 점수 조건은 게임 종료 보상 계산이 한 번 호출된다는 전제로
처리하며 `maxActivations`를 별도로 누적 검사하지 않는다. 보상 계산을 한 게임
중 여러 번 호출하는 구조로 바꾼다면 해당 트리거에도 발동 횟수 상태를 연결해야
한다.

### 8.6 골드와 경험치 보상

기본 보상:

```text
baseGold = 생존 초 × 100
baseExp  = 생존 초 × 10
```

최종 보상:

```text
final = (base + flatBonus) × (1 + rateBonus)
```

결과가 음수가 되면 0으로 제한한다.

---

## 9. JSON 카탈로그 연결 관계

```text
characters.json
  ├─ defaultStatProfileId ──→ statProfiles[].id
  ├─ defaultCharacterId ────→ characters[].id
  ├─ defaultSkinId ─────────→ skins[].id
  ├─ characters[].statProfileId ───────→ statProfiles[].id
  └─ characters[].stageStatProfileIds ─→ statProfiles[].id

items.json
  ├─ mainAbilityId ─────────→ item_abilities.json abilities[].id
  ├─ secondaryAbilityIds[] ─→ item_abilities.json abilities[].id
  └─ conflictingItemIds[] ──→ items.json items[].id

initial_inventory.json
  ├─ items[].itemId ────────→ items.json items[].id
  ├─ characters[].characterId → characters.json characters[].id
  └─ skins[].skinId ────────→ characters.json skins[].id

UserData
  ├─ inventory[].itemId ────→ items.json items[].id
  ├─ characters[].characterId → characters.json characters[].id
  ├─ skins[].skinId ────────→ characters.json skins[].id
  ├─ characterInstanceId ───→ characters[].instanceId
  ├─ skinInstanceId ────────→ skins[].instanceId
  └─ itemSlots[] ───────────→ inventory[].instanceId
```

출시 후에는 아이템, 옵션, 캐릭터, 스킨 ID를 변경하거나 다른 데이터에
재사용하지 않는다. 기존 사용자 저장 데이터가 해당 ID를 참조하기 때문이다.

---

## 10. 신규 아이템 옵션 추가

### A. 기존 능력치와 기존 트리거를 사용하는 옵션

예: 항상 이동속도 +50

`item_abilities.json`의 `abilities`에 추가한다.

```json
{
  "id": "move_speed_50",
  "name": "강한 질풍",
  "description": "이동 속도 +50",
  "stat": "moveSpeed",
  "value": 50,
  "stackRule": "add",
  "trigger": {
    "type": "always"
  }
}
```

기존 `stat`과 `trigger.type`을 사용한다면 Dart 코드를 추가할 필요가 없다.

### B. 기존 능력치의 조건부 옵션

예: 60초 이상 생존하면 골드 +25%

```json
{
  "id": "survive_60_gold_rate_25_once",
  "name": "장기 생존 보상",
  "description": "60초 이상 생존 시 골드 +25% · 1회",
  "stat": "goldRate",
  "value": 0.25,
  "stackRule": "none",
  "trigger": {
    "type": "survivalTimeAtLeast",
    "threshold": 60,
    "maxActivations": 1
  }
}
```

비율은 `25`가 아니라 `0.25`로 기록한다.

---

## 11. 신규 아이템 추가

예: 이동속도 +50의 레어 장화 추가

### 1단계: 옵션 준비

앞 절의 `move_speed_50`을 `item_abilities.json`에 추가한다.

### 2단계: 아이콘 준비

기본 에셋:

```text
assets/images/items/storm_boots.png
```

해상도별 변형:

```text
assets/images/items/2.0x/storm_boots.png
assets/images/items/3.0x/storm_boots.png
```

현재 권장 크기는 기본 64px, 2.0x 128px, 3.0x 192px의 투명 PNG다.

등급 프레임은 `rarity`에 따라 공통 프레임이 자동으로 합성된다.

### 3단계: `items.json`에 추가

```json
{
  "id": "storm_boots",
  "name": "폭풍의 장화",
  "description": "폭풍처럼 빠르게 이동할 수 있는 장화입니다.",
  "iconKey": "boots",
  "iconAssetPath": "assets/images/items/storm_boots.png",
  "rarity": "rare",
  "mainAbilityId": "move_speed_50",
  "secondaryAbilityIds": [],
  "conflictingItemIds": [],
  "tags": ["boots", "movement"],
  "enabled": true,
  "sortOrder": 80
}
```

허용 등급:

```text
normal
rare
epic
unique
legendary
```

`exclusiveGroup`은 필요할 때만 추가한다.

```json
{
  "exclusiveGroup": "movement_boots"
}
```

같은 그룹의 아이템끼리는 동시에 장착할 수 없다.

### 4단계: 최초 지급 여부 결정

모든 사용자가 처음부터 보유해야 한다면 `initial_inventory.json`에 추가한다.

무제한:

```json
{
  "itemId": "storm_boots",
  "usageType": "unlimited"
}
```

기간제:

```json
{
  "itemId": "storm_boots",
  "usageType": "timeLimited",
  "durationDays": 7
}
```

횟수제:

```json
{
  "itemId": "storm_boots",
  "usageType": "countLimited",
  "maxUses": 5
}
```

최초 지급하지 않는다면 `initial_inventory.json`은 수정하지 않는다.
게임 보상이나 상점에서 `grantItem()`을 호출해 지급한다.

### 5단계: 대체 아이콘 확인

`iconKey`는 이미지 로딩 실패 시 Material 아이콘을 선택하는 값이다.
현재 UI가 알지 못하는 키는 일반 인벤토리 아이콘으로 표시된다. 특별한 대체
아이콘이 필요하면 `item_management_page.dart`의 `_itemIcon()` 매핑을
추가한다.

### 6단계: 테스트

```powershell
dart analyze lib test
flutter test
```

`asset_registry_test.dart`가 아이콘 기본·2.0x·3.0x 파일 존재 여부를
검사한다.

---

## 12. 신규 캐릭터 능력치 프로필 추가

예: HP 12, 이동속도 240의 방어형 프로필

`characters.json`의 `statProfiles`에 추가한다.

```json
{
  "id": "tank_player",
  "maxHp": 12,
  "moveSpeed": 240,
  "goldBonusRate": 0,
  "goldBonus": 0,
  "expBonusRate": 0,
  "expBonus": 0
}
```

프로필만 추가하면 아직 획득 가능한 캐릭터 종류가 생기지는 않는다.
같은 파일의 `characters`에 캐릭터 정의를 추가한다.

```json
{
  "id": "tank_character",
  "name": "수호 기사",
  "statProfileId": "tank_player",
  "stageStatProfileIds": {
    "map1": "tank_player",
    "map2": "tank_player",
    "map3": "tank_player"
  },
  "enabled": true
}
```

`statProfileId`는 메인화면과 기본 상황에서 사용하고,
`stageStatProfileIds`는 맵별로 다른 수치를 사용해야 할 때 지정한다.
맵 코드가 없으면 `statProfileId`로 폴백한다.

### 신규 사용자에게 최초 지급

`initial_inventory.json`에 추가한다.

```json
{
  "characterId": "tank_character"
}
```

지급 시 `chr_` 접두어의 ULID가 자동 생성된다.

### 플레이 중 지급

```dart
final owned = ref
    .read(userDataProvider.notifier)
    .grantCharacter('tank_character');
```

### 장착

```dart
ref
    .read(userDataProvider.notifier)
    .equipCharacter(owned.instanceId);
```

장착 정보에는 `tank_character`가 아니라 사용자가 획득한
`chr_...` 인스턴스 ID가 저장된다.

현재 사용자 데이터와 맵 능력치 연결은 구현되어 있으나, 캐릭터를 선택하는
전용 UI는 아직 없다. UI를 추가할 때는 `UserData.characters`를 표시하고
`equipCharacter()`를 호출하면 된다.

### 기본 캐릭터로 지정

신규 사용자의 기본 캐릭터로 사용하려면:

```json
{
  "defaultCharacterId": "tank_character"
}
```

---

## 13. 신규 스킨 추가

### 1단계: 이미지 에셋 추가

예:

```text
assets/images/player_skin/blue_knight/right_direction.png
```

현재 `pubspec.yaml`은 일부 스킨 파일을 개별 등록하고 있다. 새 스킨 파일을
추가하면 `pubspec.yaml`의 assets 목록에도 경로를 추가해야 한다.

### 2단계: `characters.json`에 추가

```json
{
  "id": "blue_knight",
  "name": "푸른 기사",
  "spritePath": "player_skin/blue_knight/right_direction.png",
  "statBonuses": {
    "maxHp": 2,
    "moveSpeed": 10,
    "goldBonusRate": 0,
    "goldBonus": 0,
    "expBonusRate": 0.1,
    "expBonus": 0
  }
}
```

스킨 카탈로그 ID는 `OwnedSkin.skinId`가 참조하므로 출시 후 변경하지 않는다.

신규 사용자에게 지급하려면 `initial_inventory.json`의 `skins`에 추가한다.

```json
{
  "skinId": "blue_knight"
}
```

지급 시 `skn_` 접두어의 ULID가 자동 생성된다. 플레이 중에는
`grantSkin('blue_knight')`으로 지급하고 `equipSkin(instanceId)`로 장착한다.

### 3단계: 기본 스킨 여부 결정

신규 사용자의 기본 스킨으로 지정하려면:

```json
{
  "defaultSkinId": "blue_knight"
}
```

기존 사용자는 저장된 `skinInstanceId`가 유지된다. saveVersion 2 이하의
`playerSkinId`는 로딩 시 해당 스킨을 보유한 `skn_` 인스턴스로 자동
마이그레이션된다.

### 4단계: 애니메이션 스킨

가로 스프라이트시트라면 다음 필드를 추가한다.

```json
{
  "frameWidth": 32,
  "frameHeight": 32,
  "frameCount": 6,
  "stepTime": 0.1
}
```

---

## 14. 완전히 새로운 능력치 종류 추가

“EXP +30%”처럼 기존 `stat`의 다른 수치를 추가하는 것은 JSON 변경만으로
가능하다.

반면 공격력, 방어력, 치명타 확률처럼 현재 존재하지 않는 능력치 축을 추가하려면
Dart 코드와 실제 소비 로직을 함께 수정해야 한다.

예: `attackPower` 추가

### 1단계: `AbilityStats` 확장

`ability_stats.dart`에 다음을 반영한다.

- 생성자 필드
- `fromJson()`
- `add()`
- `addValues()`
- `toString()`

### 2단계: `ItemStat` 확장

`item_stat.dart`에 추가한다.

```dart
enum ItemStat {
  // ...
  attackPower,
}
```

### 3단계: 아이템 효과 매핑

`ItemEffectRuntime._addAbility()`의 switch에 추가한다.

```dart
ItemStat.attackPower =>
  current.addValues(attackPower: ability.value.round()),
```

### 4단계: 실제 게임 로직 연결

능력치를 모델에 추가하는 것만으로 게임 효과가 발생하지 않는다.
공격을 계산하는 실제 코드가 `player.stats.attackPower`를 사용해야 한다.

### 5단계: UI 추가

다음 화면 중 필요한 곳에 표시를 추가한다.

- 메인화면 능력치 요약
- 아이템 정비창 장착 효과
- 게임 HUD

### 6단계: JSON 키 문서와 테스트

- `assets/data/catalog/KEYS.md` 업데이트
- 기본 캐릭터 프로필 파싱 테스트
- 아이템 패시브 합산 테스트
- 실제 전투 반영 테스트

---

## 15. 새로운 조건부 발동 종류 추가

예: 적 처치 수가 10 이상일 때 발동

단순 JSON 추가만으로는 지원되지 않는다.

1. `ItemTriggerType`에 새 값 추가
2. `ItemTrigger.description` 표시 문구 추가
3. 게임에서 해당 사건이 발생하는 시점에 효과 엔진 호출
4. `ItemEffectRuntime`에 조건 평가 로직 추가
5. 즉시 효과인지 보상 효과인지 결정
6. 최대 발동 횟수 테스트 추가
7. `KEYS.md`의 허용 트리거 목록 갱신

새로운 트리거 이름을 JSON에 먼저 작성하면 `values.byName()`에서 로딩 오류가
발생한다. Dart 지원을 먼저 추가한 뒤 JSON을 등록한다.

---

## 16. 현재 구조에서 주의할 점

### JSON에는 주석을 작성할 수 없다

표준 JSON은 `//`와 `/* */` 주석을 지원하지 않는다. 키 설명은
`assets/data/catalog/KEYS.md`에 작성한다.

### `stackRule`의 확장 규칙은 아직 구현되지 않았다

현재 `add`, `none` 값이 데이터에 있으나 실제 패시브 계산은 모두 가산이다.
`multiply`, `max`, `unique`를 사용하려면 엔진 구현이 필요하다.

### 카탈로그 ID를 삭제하면 기존 보유 데이터가 사라질 수 있다

`UserData.fromJson()`은 카탈로그에 없는 `itemId`를 가진 사용자 아이템을
복원 목록에서 제외한다. 판매 중지 아이템은 삭제 대신 `enabled: false`로
유지하는 것이 안전하다.

### 스킨 ID가 없으면 기본 스킨으로 대체된다

저장된 `OwnedSkin.skinId`가 카탈로그에 없으면 해당 보유 스킨을 복원
목록에서 제외한다. 장착했던 스킨 인스턴스가 없어지면 최초 지급 스킨 중
기본 스킨 인스턴스로 대체한다.

### 맵 능력치와 메인화면 능력치는 다를 수 있다

메인화면은 장착 캐릭터의 `statProfileId`, 각 맵은 같은 캐릭터의
`stageStatProfileIds[mapCode]`를 사용한다. 맵별 프로필이 없으면 기본
`statProfileId`로 폴백한다.

### 스킨 선택은 보유 인스턴스를 기준으로 한다

메인화면은 `UserData.skins`에 있는 `OwnedSkin`만 순회한다. 카탈로그에만
등록하고 지급하지 않은 스킨은 선택할 수 없다.

---

## 17. 검증 체크리스트

### 아이템 또는 옵션 변경

- [ ] 아이템 ID가 중복되지 않는가
- [ ] 옵션 ID가 중복되지 않는가
- [ ] `mainAbilityId`가 실제로 존재하는가
- [ ] 모든 `secondaryAbilityIds`가 존재하는가
- [ ] `rarity` 철자가 enum과 일치하는가
- [ ] 비율 값이 `0.2 = 20%` 규칙을 따르는가
- [ ] 아이콘 기본·2.0x·3.0x 파일이 존재하는가
- [ ] 최초 지급 인스턴스 ID가 중복되지 않는가
- [ ] 기간제에 `durationDays`가 존재하는가
- [ ] 횟수제에 1 이상의 `maxUses`가 존재하는가

### 캐릭터 또는 스킨 변경

- [ ] 프로필 ID와 스킨 ID가 중복되지 않는가
- [ ] `defaultStatProfileId`가 실제 프로필을 가리키는가
- [ ] `defaultSkinId`가 실제 스킨을 가리키는가
- [ ] 스킨 이미지가 `pubspec.yaml`에 등록되어 있는가
- [ ] `spritePath`에 `assets/images/`를 중복 작성하지 않았는가
- [ ] 애니메이션 프레임 크기와 개수가 실제 이미지와 맞는가

### 실행 검증

```powershell
dart format lib test
dart analyze lib test
flutter test
flutter build apk --debug
```

카탈로그를 사용하는 단위·위젯 테스트는 실행 전에
`CatalogService.initialize()`가 필요하다. 현재 테스트에서는
`test/catalog_test_helper.dart`가 이 초기화를 담당한다.

---

## 18. 권장 추가 작업

현재 구조를 더 확장할 계획이라면 다음 순서가 적절하다.

1. `stackRule`의 `multiply`, `max`, `unique` 실제 집계 구현
2. 아이템·캐릭터·스킨 획득 경로와 거래 ID 메타데이터 추가
3. 캐릭터 선택 전용 UI 추가
4. 아이템 강화 도입 시 `OwnedItem.enhancementLevel` 추가
5. 강화 비용은 별도의 `item_enhancements.json`에서 관리
6. JSON Schema 또는 빌드 전 카탈로그 검증 도구 추가

이 구조에서는 정적 정의는 JSON 카탈로그가 담당하고, 사용자별 상태는
`UserData`가 담당하며, 실제 동작은 `ability/` 모델과 효과 엔진이 담당한다.
