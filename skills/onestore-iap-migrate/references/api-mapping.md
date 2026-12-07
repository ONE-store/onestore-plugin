# PBL ↔ 원스토어 대응표

**이 표는 이름이 비슷해서 짐작한 것이 아니라 양쪽 공개 레퍼런스를 대조해 확인한 것이다.** 표에 없는 것은 대응이 확인되지 않은 것이므로 짐작해 채우지 않는다.

**원스토어 API 의 자세한 사양은 여기 다시 적지 않는다** — 원스토어 연동 스킬의 `sdk-context.md` 가 원본이고, 공개 문서는 <https://onestore-dev.gitbook.io/dev/tools/billing/v21> 이다. 이 파일은 **PBL 의 무엇이 원스토어의 무엇이 되는가**만 담는다.

## 호출 대응

| 단계 | PBL 8·9 | 원스토어 SDK 21 |
|---|---|---|
| 클라이언트 생성 | `BillingClient.newBuilder(ctx)` + `enablePendingPurchases(...)` | `PurchaseClient.newBuilder(ctx)` + **`setBase64PublicKey(...)`** |
| 연결 | `startConnection(BillingClientStateListener)` | `startConnection(PurchaseClientStateListener)` |
| 연결 콜백 | `onBillingSetupFinished(BillingResult)` · `onBillingServiceDisconnected()` | `onSetupFinished(IapResult)` · `onServiceDisconnected()` |
| 성공 판정 | `billingResult.responseCode == BillingResponseCode.OK` | **`iapResult.isSuccess`** |
| 상품 조회 | `queryProductDetailsAsync(QueryProductDetailsParams)` → `ProductDetails` | `queryProductDetailsAsync(ProductDetailsParams)` → `List<ProductDetail>` |
| 결제창 파라미터 | `BillingFlowParams` + `ProductDetailsParams.setProductDetails(객체)`, 구독은 `setOfferToken` 필수 | `PurchaseFlowParams.setProductId(문자열)` + `setProductType(...)` |
| 결제창 실행 | `launchBillingFlow(activity, params)` | `launchPurchaseFlow(activity, params)` |
| 계정 식별자 | `setObfuscatedAccountId(v)` / 읽기 `purchase.accountIdentifiers.obfuscatedAccountId` | `setDeveloperPayload(v)` / 읽기 `purchaseData.developerPayload` |
| 결제 결과 | `onPurchasesUpdated(BillingResult, List<Purchase>)` | `onPurchasesUpdated(IapResult, List<PurchaseData>)` |
| 소비 | `ConsumeParams.setPurchaseToken(토큰)` → `consumeAsync` | `ConsumeParams.setPurchaseData(객체)` → `consumeAsync` |
| 승인 | `AcknowledgePurchaseParams.setPurchaseToken(토큰)` → `acknowledgePurchase` | `AcknowledgeParams.setPurchaseData(객체)` → `acknowledgeAsync` |
| 소유 목록 | `queryPurchasesAsync(QueryPurchasesParams)` | `queryPurchasesAsync(productType 문자열, listener)` |
| 토큰 필드 | `purchase.purchaseToken` | `purchaseData.purchaseToken` — **이름도 뜻도 같다** |
| 상품 ID 필드 | `purchase.products[0]` (리스트) | `purchaseData.productId` (단수) |
| **구독 업그레이드** | `BillingFlowParams.setSubscriptionUpdateParams(SubscriptionUpdateParams.newBuilder().setOldPurchaseToken(t))` | **`PurchaseFlowParams.setSubscriptionUpdateParams(SubscriptionUpdateParams.newBuilder().setOldPurchaseToken(t))`** — 클래스·메서드 이름이 같다 |

> **정보가 줄어드는 방향이라 옮기기 쉽다.** PBL 은 결제창에 조회로 받은 `ProductDetails` 객체(구독이면 `offerToken` 까지)를 넣어야 하지만, 원스토어는 **상품 ID 문자열만** 있으면 된다.

**매니저 템플릿이 위 호출을 이미 감싸고 있다.** 리스너를 이식할 때 이 표를 직접 쓸 일은 드물고, 기존 코드가 무엇을 하고 있었는지 읽을 때 쓴다.

## 값 충돌 넷 — 컴파일도 실행도 되는데 판정만 뒤집힌다

**이식한 코드에 숫자·문자열 리터럴이 남아 있으면 여기서 조용히 깨진다.** 상수 이름으로 비교하게 고친다.

### ① 구매 상태 — 값이 정반대다

| | PBL `Purchase.PurchaseState` | 원스토어 `PurchaseData.PurchaseState` |
|---|---|---|
| 0 | `UNSPECIFIED_STATE` | **`PURCHASED`** |
| 1 | **`PURCHASED`** | `CANCEL` |
| 2 | `PENDING` | `REFUND` |

**`purchaseState == 1` 은 PBL 에서 "구매됨", 원스토어에서 "취소"다.** 가장 위험한 리터럴이다.
원스토어에는 `PENDING` 에 해당하는 상태가 없다.

### ② 상품 타입 — 구독 문자열이 다르다

| | PBL `BillingClient.ProductType` | 원스토어 `PurchaseClient.ProductType` |
|---|---|---|
| 관리형 | `INAPP` = `"inapp"` | `INAPP` = `"inapp"` — **같다** |
| 구독 | `SUBS` = **`"subs"`** | `SUBS` = **`"subscription"`** |

`"subs"` 리터럴이 남으면 조회도 회수도 빈 목록으로 돌아온다. 원스토어에는 `AUTO`(월정액)·`ALL`(조회 전용)이 더 있다.

### ③ 응답 코드 — **0~8은 같고 그 바깥이 다르다**

원스토어가 옛 PBL 체계를 따랐기 때문에 **0~8은 값도 의미도 일치한다.**

| 값 | PBL | 원스토어 |
|:---:|---|---|
| 0~8 | `OK` · `USER_CANCELED` · `SERVICE_UNAVAILABLE` · `BILLING_UNAVAILABLE` · `ITEM_UNAVAILABLE` · `DEVELOPER_ERROR` · `ERROR` · `ITEM_ALREADY_OWNED` · `ITEM_NOT_OWNED` | 같은 순서로 `RESULT_` 접두사가 붙는다 |
| PBL 에만 | `SERVICE_DISCONNECTED` = -1 · `FEATURE_NOT_SUPPORTED` = -2 · `SERVICE_TIMEOUT` = -3 · `NETWORK_ERROR` = 12 | 없다 |
| 원스토어에만 | 없다 | `RESULT_FAIL` = 9 · **`RESULT_NEED_LOGIN` = 10** · **`RESULT_NEED_UPDATE` = 11** · `RESULT_SECURITY_ERROR` = 12 · `RESULT_BLOCKED_APP` = 13 · `RESULT_NOT_SUPPORT_SANDBOX` = 14 · `RESULT_EMERGENCY_ERROR` = 99999 |

**더 위험한 것은 아래쪽이다.** 0~8이 맞아떨어지니 이식이 잘된 것처럼 보이는데:

- **10·11이 기존 코드의 `else` 로 떨어진다** — 로그인 유도·스토어 업데이트 유도가 뜨지 않고 "알 수 없는 오류"만 보인다. 매니저 템플릿의 `onLoginRequired`·`onUpdateRequired` 콜백이 있는 이유가 이것이다. **반드시 채운다**
- **12가 양쪽에 있는데 뜻이 다르다** — PBL 은 네트워크 오류, 원스토어는 보안 오류다. `== 12` 비교가 있으면 블로커다
- 음수 비교(`< 0`·`== -1`)는 원스토어에서 영원히 참이 되지 않는다

원스토어 SDK 내부 오류 코드(1001 이상)는 별도 체계다 — 원스토어 연동 스킬의 `sdk-context.md` 응답 코드 절을 본다.

### ④ 구독 교체 모드 — 이름 체계가 통째로 다르고 값도 어긋난다

PBL 은 7.0.0 에서 `ProrationMode` 를 버리고 `ReplacementMode` 로 갈았는데, **원스토어는 옛 이름과 옛 값을 그대로 쓴다.**

| 뜻 | PBL `ReplacementMode` | 원스토어 `ProrationMode` |
|---|:---:|:---:|
| 알 수 없음 | `UNKNOWN_REPLACEMENT_MODE` = **0** | `UNKNOWN_SUBSCRIPTION_UPGRADE_DOWNGRADE_POLICY` = **0** |
| 즉시 · 기간 비례 | `WITH_TIME_PRORATION` = **1** | `IMMEDIATE_WITH_TIME_PRORATION` = **1** |
| 즉시 · 차액 청구 | `CHARGE_PRORATED_PRICE` = **2** | `IMMEDIATE_AND_CHARGE_PRORATED_PRICE` = **2** |
| 즉시 · 비례 없음 | `WITHOUT_PRORATION` = **3** | `IMMEDIATE_WITHOUT_PRORATION` = **3** |
| 즉시 · 전액 청구 | `CHARGE_FULL_PRICE` = **5** | **없다** |
| 다음 주기부터 | `DEFERRED` = **6** | `DEFERRED` = **4** |

**0~3 만 값이 맞고 그 뒤가 어긋난다.**

- **`DEFERRED` 를 숫자로 옮기면 조용히 다른 모드가 된다** — PBL 의 6 은 원스토어에 없는 값이고, 원스토어의 4 는 PBL 에서 결번이다. 이 표에서 가장 위험한 줄이다
- **`CHARGE_FULL_PRICE`(5) 는 원스토어에 대응이 없다.** 발견하면 옮기지 않고 **알린다** — 어느 모드로 대신할지는 과금 정책이라 개발자가 정한다
- **반드시 상수 이름으로 치환한다.** 숫자 리터럴이 남아 있으면 블로커다

## 상품 ID는 되돌려 넘긴다

**구글에 등록한 ID 와 원스토어에 등록한 ID 는 다른 것이 정상이다.** 등록처가 다르다.

기존 지급 함수는 구글 ID 로 분기하고 있다. 여기에 원스토어 구매의 `productId` 를 그대로 넘기면 **어느 분기에도 안 걸린다 — 예외도 로그도 없이 지급만 빠진다.**

- **매니저 상수**(조회 목록·소비성 목록)는 **원스토어 ID** 를 쓴다
- **지급 함수에 넘기는 값**은 **앱이 원래 쓰던 ID** 로 되돌린다
- 되돌리는 맵은 **리스너 안에만** 둔다. **기존 앱 코드를 고치지 않는 것이 이 방식의 값어치다**
- **매핑에 없는 ID 는 조용히 넘기지 않는다** — 로그를 남기고 멈춘다. 등록 누락을 여기서 잡는다
- **ID 가 우연히 같아도 같은 코드를 쓴다.** 맵이 항등식이 될 뿐이고, "같으면 생략" 분기를 두지 않는다

더 깔끔한 형태(앱 내부 상품 키를 따로 두고 마켓별로 매핑)는 **기존 지급 함수까지 고쳐야 하므로 제안만 하고 하지 않는다.**

## PBL 에 원본이 없는 것

옮길 대상이 없으므로 "전환"이 아니라 **"추가"** 다. 템플릿 기본 동작으로 넣고 UX 를 바꿀지 묻는다.

| 무엇 | 원스토어 |
|---|---|
| 스토어 앱 설치·업데이트 유도 | `RESULT_NEED_UPDATE` → `launchUpdateOrInstallFlow(activity)` |
| 스토어 계정 로그인 유도 | `RESULT_NEED_LOGIN` → `GaaSignInClient` (`silentSignIn`·`launchSignInFlow`) |
| 구독 관리 화면 | `launchManageSubscription(activity, SubscriptionParams)` — 구독을 파는 앱이면 넣는다 |

구독 해지·재개(`manageRecurringProductAsync`)는 **이번 범위 밖**이다. 있음/없음만 알리고 원스토어 공개 문서를 안내한다.
