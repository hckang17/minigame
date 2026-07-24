# 게임 카탈로그 관리

현재 구조와 신규 콘텐츠 추가 절차의 전체 설명은
`docs/GAME_CATALOG_AND_CONTENT_GUIDE.md`를 참고한다.

앱은 시작할 때 `CatalogService.initialize()`를 호출하여
`assets/data/catalog/`의 JSON 카탈로그를 메모리에 올린다.

표준 JSON에는 주석 문법이 없으므로 각 키의 상세 설명은 카탈로그 폴더의
`KEYS.md`에서 관리한다.

## 파일 역할

- `items.json`: 시스템에 존재하는 아이템의 정적 정보
- `item_abilities.json`: 아이템이 ID로 참조하는 반복 옵션
- `characters.json`: 기본·맵별 캐릭터 능력치 프로필과 스킨 보정치
- `initial_inventory.json`: 신규 사용자에게 최초 지급하는 아이템·캐릭터·스킨

## 아이템과 사용자 인스턴스

아이템 카탈로그에는 사용기간이나 사용횟수를 기록하지 않는다. 같은 아이템도
획득 경로에 따라 무제한, 기간제 또는 횟수제로 지급될 수 있기 때문이다.

사용자 저장 데이터의 `OwnedItem`이 다음 값을 가진다.

- `itemId`: 시스템 아이템 카탈로그 ID
- `instanceId`: 지급 시 생성되는 `itm_` ULID
- `usageType`: `unlimited`, `timeLimited`, `countLimited`
- `acquiredAt`: 획득 시각
- `expiresAt`: 기간제 만료 시각
- `usesRemaining`: 횟수제 잔여 횟수

## 데이터 수정 규칙

1. 출시한 아이템·옵션 ID는 이름이 바뀌어도 변경하거나 재사용하지 않는다.
2. 아이템의 `mainAbilityId`, `secondaryAbilityIds`는 반드시
   `item_abilities.json`에 존재해야 한다.
3. 신규 지급을 막을 때는 아이템을 삭제하지 말고 `enabled`를 `false`로 바꾼다.
4. 퍼센트 수치는 `0.2 = 20%` 형식으로 기록한다.
5. JSON 구조를 변경하면 `schemaVersion`과 로더의 마이그레이션을 함께 변경한다.

잘못된 ID 참조, 중복 ID, 지원하지 않는 스키마 버전은 앱 시작 단계에서 오류로
처리된다.

장착형 아이템, 캐릭터, 스킨은 각각 `itm_`, `chr_`, `skn_` ULID를 가진
사용자 보유 인스턴스로 저장한다. 장착 상태는 카탈로그 ID가 아니라 해당
인스턴스 ID를 참조한다.

## Dart 능력 모델

카탈로그의 개별 옵션 수치는 JSON에서 관리하고, Dart 코드는
`lib/model/ability/`에서 동작 단위로 나눈다.

- `ability_stats.dart`: 캐릭터 기본 수치, 스킨 보정, 아이템 보정의 공통 값 객체
- `item_stat.dart`: 아이템 효과가 변경할 수 있는 능력치 종류
- `item_trigger.dart`: 패시브와 조건부 발동 조건
- `item_ability.dart`: 모든 아이템 옵션의 공통 계약
- `passive_item_ability.dart`: 항상 적용되는 옵션
- `conditional_item_ability.dart`: 조건을 만족할 때 발동하는 옵션
- `item_ability_catalog.dart`: JSON 옵션을 ID로 제공하는 카탈로그

수치가 다른 옵션마다 Dart 파일을 만들지 않는다. 예를 들어 `exp_rate_20`과
`exp_rate_30`은 모두 `item_abilities.json`에 선언하고 동일한
`PassiveItemAbility` 동작을 재사용한다.
