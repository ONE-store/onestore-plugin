# PBL 코드 읽기 가이드

**기준은 PBL 8·9다.** 둘은 이 가이드가 쓰는 범위에서 소스가 같아 한 벌로 덮는다.

> **8 미만에는 적용하지 않는다.** 7 이하는 이 절차의 범위 밖이고, 진단에서 멈춘다
> (`migrate-checks.md` 「버전으로 갈리는 것」). 조회 콜백부터 다르다 — 8 부터
> `queryProductDetailsAsync` 의 두 번째 인자가 `QueryProductDetailsResult` 이고 7 이하는
> `List<ProductDetails>` 를 바로 받는다. 4 이하(`SkuDetails`)는 상품 모델 자체가 다르다.

> [!info] 이 가이드가 무엇을 보고 쓰였나
> 구글 공식 결제 샘플(<https://github.com/googlesamples/play-billing-samples>)의 세 모듈과
> 공식 레퍼런스(<https://developer.android.com/google/play/billing>)를 대조해 썼다.
> **공식 샘플은 Java 다** — 아래 예시가 Kotlin 이어도 같은 구조를 Java 에서 찾으면 된다.

> [!tip] Java 든 Kotlin 이든 **찾는 이름은 같다**
> PBL 은 Java 라이브러리라 Kotlin 에서도 같은 API 를 부른다 — `setProductId` · `consumeAsync` ·
> `acknowledgePurchase` · `setObfuscatedAccountId` 는 언어와 무관하게 같은 문자열이다.
> **다른 것은 접근 문법뿐이다.**
>
> | | Java | Kotlin |
> |---|---|---|
> | 게터 | `purchase.getProducts().get(0)` | `purchase.products[0]` |
> | 중첩 게터 | `details.getOneTimePurchaseOfferDetails().getFormattedPrice()` | `details.oneTimePurchaseOfferDetails?.formattedPrice` |
> | 콜백 | 익명 내부 클래스 | 람다 · `object :` |
>
> **그래서 게터 이름으로 검색하지 말고 API 이름으로 검색한다** — `getProducts` 로 찾으면 Kotlin
> 코드가 안 걸리고, `oneTimePurchaseOfferDetails` 로 찾으면 양쪽 다 걸린다.

## 코드가 어떻게 생겼나 — 대개 이 모양이다

공식 샘플 세 모듈이 전부 같은 골격이다. 개발사 코드도 대개 여기서 크게 벗어나지 않는다.

| 무엇 | 공식 샘플의 이름 | 하는 일 |
|---|---|---|
| 결제 래퍼 클래스 | `BillingServiceClient` | `BillingClient` 생성·연결·조회·결제창·후처리 |
| 결과 콜백 인터페이스 | `BillingServiceClientListener` | 화면에 결과를 알린다 |
| 화면 | `MainActivity` | **상품 목록 상수를 들고 있다** |

**결제 래퍼부터 찾는다** — `BillingClient` 를 필드로 가진 클래스다. 이름은 앱마다 다르다(`BillingManager`·`PurchaseHelper`·`IapClient` …).

## 무엇을 어디서 읽나

| 뽑을 것 | 어디를 보나 |
|---|---|
| **상품 ID 목록** | `Product.newBuilder().setProductId(...)` 에 들어가는 값 |
| **상품 타입** | 같은 빌더의 `.setProductType(...)` — `ProductType.INAPP` / `.SUBS` |
| **소비성 여부** | 후처리 갈림길 — 아래 「소비성 판정」 |
| **지급 함수** | `PURCHASED` 분기에서 부르는 앱 함수 — 아래 「지급과 알림을 가른다」 |
| 계정 식별자 | `BillingFlowParams` 빌더의 `.setObfuscatedAccountId(...)` |
| 구독 업그레이드 | `.setSubscriptionUpdateParams(...)` — 아래 「구독 업그레이드」 |
| 가격 표시 | `oneTimePurchaseOfferDetails?.formattedPrice`, 구독은 `subscriptionOfferDetails → pricingPhases → pricingPhaseList` |
| 생명주기 | `startConnection` · `endConnection` · 회수를 부르는 자리와 그 시점 |

> [!warning] 상품 목록이 결제 클래스 안에 없는 경우가 흔하다
> 공식 샘플은 **액티비티**가 `ImmutableList<Product> PRODUCT_LIST` 를 들고 있고 연결 시작 함수에
> 인자로 넘긴다. 결제 클래스만 읽으면 상품이 하나도 안 나온다.
> **`setProductId` 에 들어가는 값을 역추적해 그 상수가 선언된 파일까지 간다.**
> 서버가 목록을 내려주는 앱이면 코드에 상수가 없다 — 그때는 **묻는다.**

## 소비성 판정

`PURCHASED` 분기의 **후처리 갈림길**을 본다. 넷 중 하나다.

| 모양 | 어떻게 읽나 |
|---|---|
| ① 상수 집합으로 가른다 | **가장 쉽다.** 그 집합이 곧 소비성 목록이다 |
| ② `when`/`switch` 로 상품마다 가른다 | 각 분기가 `consumeAsync` 로 가는지 `acknowledgePurchase` 로 가는지 따라간다 |
| ③ **상품 ID 의 접두사·패턴으로 가른다** | **공식 샘플이 이 방식이다** — 아래 |
| ④ 타입으로 가른다(`INAPP` 이면 소비) | **위험하다.** 영구성 일회성 상품(광고 제거 등)이 있으면 그 코드가 이미 틀렸을 수 있다. 「확인 필요」로 적고 묻는다 |

공식 샘플의 ③ 이 이렇게 생겼다.

```java
private static final String CONSUMABLE_PRODUCT_PREFIX = "consumable_";

private boolean shouldConsume(Purchase purchase) {
    return purchase.getProducts().stream()
        .allMatch(productId -> productId.startsWith(CONSUMABLE_PRODUCT_PREFIX));
}
```

- **규칙을 읽어서 상품마다 판정 결과를 표로 펼친다.** 규칙 자체를 옮기지 않는다 — **원스토어 상품 ID 는 그 접두사 규칙을 안 따를 수 있다.** 실제로 마켓마다 ID 체계가 다른 것이 정상이다
- **ID 에서 의미를 추론하지 않는다.** 앱이 ID 로 판정하고 있으면 **그 앱의 규칙**을 읽는 것이고, 우리가 ID 를 해석하는 것이 아니다. 이름과 ID 가 어긋난 상품은 실제로 있다

**갈림 조건을 코드로 못 읽으면 「확인 필요」다.** 추측하지 않는다 — 소비성 판정이 뒤집히면 오류 없이 깨진다(소비성을 승인하면 재구매가 막히고, 영구성을 소비하면 두 번 팔린다).

## 지급과 알림을 가른다

`PURCHASED` 분기가 함수를 **하나만** 부르면 그것이 지급 함수다. **둘 이상 부르는 것이 흔하다.**

```kotlin
val granted = rewards.grant(productId, purchase.purchaseToken)   // 지급
if (granted) listener.onPurchaseGranted(productId)               // 알림
```

**상태를 바꾸는 쪽이 지급이고, 밖으로 알리는 쪽은 아니다.** 단서는 이렇다.

| 지급으로 보는 단서 | 알림으로 보는 단서 |
|---|---|
| 반환값을 받아 검사한다 | 반환값이 없다 |
| 저장소로 간다 — `Repository`·`Store`·`Dao`·`Prefs`·`Database` 이름 | 리스너·콜백으로 간다 — `listener.`·`callback.`·`on...()` |
| `purchaseToken` 을 함께 넘긴다(중복 지급 방지) | 상품 ID 만 넘긴다 |
| 이름이 `grant`·`add`·`unlock`·`save`·`apply` 계열 | 이름이 `notify`·`show`·`update`·`emit` 계열 |

> [!warning] 콜백을 코루틴·Flow 로 감싼 Kotlin 앱은 한 겹 더 따라가야 한다
> `PURCHASED` 분기가 지급 함수를 직접 부르지 않고 **결과를 흘려보내기만** 하는 구조가 있다 —
> `_purchaseEvents.emit(...)` · `trySend(...)` · `channel.send(...)` · `continuation.resume(...)`.
> 이때 그 자리는 **지급이 아니라 전달**이다.
>
> **흘려보낸 곳을 받는 쪽까지 따라간다** — `collect`·`await`·`observe` 로 그 흐름을 구독하는
> 자리에 지급이 있다. 대개 뷰모델이나 리포지토리다. **못 따라가면 묻는다** — 이식할 자리를
> 잘못 고르면 지급이 두 번 되거나 아예 안 된다.

> [!warning] 지급 로직이 아예 없는 앱도 있다
> **공식 샘플이 그렇다** — `PURCHASED` 분기에서 로그만 찍고, 지급은 "여기서 하세요"라는 주석뿐이다
> (서버 검증 → 권리 저장 → 사용자 알림 → 후처리 순서를 주석으로 적어 두었다).
> 이때는 **비어 있다고 적고 `TODO` 로 남긴다.** 무엇을 채워야 하는지도 함께 적는다.

- **둘 다 이식한다.** 지급을 먼저 부르고, 알림은 원래 조건 그대로 뒤에 둔다
- **단서가 엇갈리면 묻는다.** 표에 두 함수를 다 적고 어느 것이 지급인지 확인받는다
- **인라인이면 옮기지 않는다.** `TODO` 로 남기고 무엇을 채울지 적는다

## 후처리 게이트를 함께 읽는다

공식 샘플은 소비·승인 앞에 게이트가 하나 있다.

```java
if (purchase.getPurchaseState() == PurchaseState.PURCHASED && !purchase.isAcknowledged()) {
    if (shouldConsume(purchase)) { /* consumeAsync */ } else { /* acknowledgePurchase */ }
}
```

`isAcknowledged()` 는 **원스토어에도 같은 이름으로 있다.** 게이트 모양을 그대로 옮긴다.

## 구독 업그레이드

`.setSubscriptionUpdateParams(...)` 가 보이면 구독 등급 변경을 파는 앱이다.

```java
BillingFlowParams.newBuilder()
    .setProductDetailsParamsList(productDetailsParamsList)
    .setSubscriptionUpdateParams(
        SubscriptionUpdateParams.newBuilder().setOldPurchaseToken(oldPurchaseToken).build())
    .build();
```

- **이전 구매 토큰을 어디서 얻는지 함께 읽는다** — 대개 `queryPurchasesAsync(SUBS)` 결과에서 온다
- **모드 값을 반드시 적어 둔다** — `setSubscriptionReplacementMode(...)` 나 숫자 리터럴이 있으면
  **그대로 옮기면 안 된다.** 원스토어와 값이 어긋난다(`api-mapping.md` 값 충돌표)

## 읽으면서 함께 적어 둘 것

- **`onPurchasesUpdated` 의 응답 코드 분기 목록** — 숫자 리터럴로 비교하는 자리가 있으면 표시해 둔다
- **결제창을 띄우는 자리 전부** — 하나로 모여 있지 않은 경우가 많다
- **회수 경로** — 회수를 부르는 자리와 그 시점(`onResume` 인가 연결 완료 시점인가). **결제 진행 중에 회수를 건너뛰는 가드가 있는지도 본다** — 없으면 후처리가 두 번 나갈 수 있다
- **`PENDING`·서버 검증·가격 다단계** — 발견하면 옮기지 않고 알린다(`migrate-checks.md`)
