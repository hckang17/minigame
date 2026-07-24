# 카탈로그 JSON 키 설명

표준 JSON은 `//`와 `/* */` 주석을 지원하지 않는다. 주석을 JSON 파일에 직접
추가하면 `jsonDecode`가 실패하므로, 각 키의 의미를 이 문서에서 관리한다.

## 공통 키

| 키 | 형식 | 의미 |
|---|---|---|
| `schemaVersion` | 정수 | 카탈로그 파일 구조 버전. 현재 로더는 `1`만 지원한다. |

## `items.json`

### 최상위

| 키 | 형식 | 의미 |
|---|---|---|
| `items` | 배열 | 시스템에 존재하는 모든 아이템 정의 |

### `items[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `id` | 문자열 | 아이템의 영구 고유 ID. 사용자 인벤토리의 `itemId`가 이 값을 참조한다. |
| `name` | 문자열 | 화면에 표시할 아이템 이름 |
| `description` | 문자열 | 아이템의 설정 및 용도 설명 |
| `iconKey` | 문자열 | 이미지 로딩 실패 시 대체 Material 아이콘을 선택하는 키 |
| `iconAssetPath` | 문자열 | Flutter 아이템 이미지 에셋 경로 |
| `rarity` | 문자열 | `normal`, `rare`, `epic`, `unique`, `legendary` 중 하나 |
| `mainAbilityId` | 문자열 | `item_abilities.json`에 존재하는 주능력 ID |
| `secondaryAbilityIds` | 문자열 배열 | `item_abilities.json`에 존재하는 보조능력 ID 목록 |
| `conflictingItemIds` | 문자열 배열 | 함께 장착할 수 없는 아이템 ID 목록 |
| `exclusiveGroup` | 문자열, 생략 가능 | 같은 값을 가진 아이템끼리 중복 장착할 수 없도록 하는 그룹 ID |
| `tags` | 문자열 배열 | 필터, 검색, 보상 조건 등에 사용하는 분류값 |
| `enabled` | 불리언 | `false`이면 기존 보유는 유지하지만 신규 지급은 차단한다. |
| `sortOrder` | 정수 | 아이템 목록과 도감의 정렬 우선순위. 낮을수록 먼저 표시된다. |

아이템 사용기간과 사용횟수는 아이템 종류의 속성이 아니므로 이 파일에 넣지
않는다. 획득 시 사용자 `OwnedItem`에 기록한다.

## `item_abilities.json`

### 최상위

| 키 | 형식 | 의미 |
|---|---|---|
| `abilities` | 배열 | 아이템이 ID로 참조할 수 있는 모든 옵션 정의 |

### `abilities[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `id` | 문자열 | 옵션의 영구 고유 ID |
| `name` | 문자열 | 옵션 이름 |
| `description` | 문자열 | UI에 표시할 완성된 옵션 설명 |
| `stat` | 문자열 | 변경할 능력치 종류 |
| `value` | 숫자 | 적용 수치. 비율은 `0.2 = 20%`로 기록한다. |
| `stackRule` | 문자열 | 동일 옵션의 합산 정책 |
| `trigger` | 객체 | 옵션이 적용되거나 발동하는 조건 |

`stat`은 다음 값을 사용할 수 있다.

| 값 | 의미 |
|---|---|
| `maxHp` | 최대 체력 |
| `moveSpeed` | 이동 속도 |
| `goldFlat` | 고정 골드 추가 |
| `expFlat` | 고정 경험치 추가 |
| `goldRate` | 골드 비율 증가 |
| `expRate` | 경험치 비율 증가 |
| `heal` | 조건 발동 시 체력 회복 |

`stackRule`은 `add`, `multiply`, `max`, `unique`, `none` 중 하나다. 현재 등록된
패시브 옵션은 `add`를 사용하고 조건부 옵션은 `none`을 사용한다.

### `trigger`

| 키 | 형식 | 의미 |
|---|---|---|
| `type` | 문자열 | 발동 조건 종류 |
| `threshold` | 숫자, 조건부 | 조건 기준값 |
| `maxActivations` | 정수, 조건부 | 한 게임에서 발동 가능한 최대 횟수 |

`type`은 다음 값을 사용한다.

| 값 | 의미 |
|---|---|
| `always` | 항상 적용되는 패시브 |
| `hpBelow` | 현재 HP 비율이 `threshold` 이하일 때 |
| `survivalTimeAtLeast` | 생존 시간이 `threshold`초 이상일 때 |
| `scoreAtLeast` | 점수가 `threshold` 이상일 때 |

## `characters.json`

### 최상위

| 키 | 형식 | 의미 |
|---|---|---|
| `defaultStatProfileId` | 문자열 | 메인화면과 별도 지정이 없는 플레이어가 사용하는 기본 능력치 프로필 ID |
| `defaultCharacterId` | 문자열 | 신규 사용자가 기본으로 장착할 캐릭터 카탈로그 ID |
| `defaultSkinId` | 문자열 | 신규 사용자의 기본 스킨 ID |
| `statProfiles` | 배열 | 캐릭터 및 맵별 기본 능력치 묶음 |
| `characters` | 배열 | 획득·장착할 수 있는 캐릭터 종류 |
| `skins` | 배열 | 획득·장착할 수 있는 스킨 종류와 보정치 |

### `statProfiles[]`

여기의 `id`는 아이템 옵션 ID가 아니다. HP, 이동속도, 보상 보정치를 하나로
묶은 **캐릭터 기본 능력치 프로필 ID**다.

예를 들어 `map1_player`는 Map 1 플레이어가 사용할 기본 수치 묶음이며,
Map 1 코드가 `CharacterCatalog.statProfileOf('map1_player')`로 조회한다.

| 키 | 형식 | 의미 |
|---|---|---|
| `id` | 문자열 | 능력치 프로필 고유 ID |
| `maxHp` | 정수 | 아이템과 스킨 보정 전 최대 체력 |
| `moveSpeed` | 숫자 | 아이템과 스킨 보정 전 초당 이동 픽셀 |
| `goldBonusRate` | 숫자 | 기본 골드 비율 보너스 |
| `goldBonus` | 정수 | 기본 고정 골드 보너스 |
| `expBonusRate` | 숫자 | 기본 경험치 비율 보너스 |
| `expBonus` | 정수 | 기본 고정 경험치 보너스 |

### `characters[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `id` | 문자열 | 캐릭터 종류의 영구 고유 ID |
| `name` | 문자열 | 화면 표시 이름 |
| `statProfileId` | 문자열 | 메인화면과 기본 상황에서 사용할 능력치 프로필 ID |
| `stageStatProfileIds` | 객체 | 맵 코드별로 사용할 능력치 프로필 ID |
| `enabled` | 불리언 | `false`이면 기존 보유는 유지하되 신규 지급을 차단한다. |

### `skins[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `id` | 문자열 | 저장 데이터가 참조하는 스킨 고유 ID |
| `name` | 문자열 | 화면 표시 이름 |
| `spritePath` | 문자열 | `assets/images/`를 기준으로 하는 Flame 이미지 경로 |
| `statBonuses` | 객체 | 해당 스킨을 장착했을 때 더해지는 능력치 |
| `frameWidth` | 정수, 생략 가능 | 애니메이션 한 프레임의 너비 |
| `frameHeight` | 정수, 생략 가능 | 애니메이션 한 프레임의 높이 |
| `frameCount` | 정수, 생략 가능 | 애니메이션 프레임 개수 |
| `stepTime` | 숫자, 생략 가능 | 한 프레임의 표시 시간(초) |

### `skins[].statBonuses`

| 키 | 형식 | 의미 |
|---|---|---|
| `maxHp` | 정수 | 최대 체력 가산값 |
| `moveSpeed` | 숫자 | 이동 속도 가산값 |
| `goldBonusRate` | 숫자 | 골드 비율 가산값 |
| `goldBonus` | 정수 | 고정 골드 가산값 |
| `expBonusRate` | 숫자 | 경험치 비율 가산값 |
| `expBonus` | 정수 | 고정 경험치 가산값 |

## `initial_inventory.json`

이 파일은 종류 카탈로그가 아니라 신규 사용자에게 아이템·캐릭터·스킨을 어떤
상태로 최초 지급할지 정의하는 지급 프리셋이다. 각 보유 인스턴스 ULID는
지급 시점에 자동 생성된다.

### 최상위

| 키 | 형식 | 의미 |
|---|---|---|
| `items` | 배열 | 신규 사용자 최초 지급 목록 |
| `characters` | 배열 | 신규 사용자 최초 캐릭터 지급 목록 |
| `skins` | 배열 | 신규 사용자 최초 스킨 지급 목록 |

### `items[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `itemId` | 문자열 | `items.json`의 아이템 ID |
| `usageType` | 문자열 | `unlimited`, `timeLimited`, `countLimited` 중 하나 |
| `durationDays` | 정수, 기간제 필수 | 획득 시점부터 사용할 수 있는 일수 |
| `maxUses` | 정수, 횟수제 필수 | 획득 시 부여되는 최대 사용 횟수 |

### `characters[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `characterId` | 문자열 | `characters.json`의 캐릭터 ID. 지급 시 `chr_` ULID가 생성된다. |

### `skins[]`

| 키 | 형식 | 의미 |
|---|---|---|
| `skinId` | 문자열 | `characters.json`의 스킨 ID. 지급 시 `skn_` ULID가 생성된다. |
