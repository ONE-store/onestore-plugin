# 연결 안내 — 개발자가 정하는 자리

**여기까지 오면 원스토어 결제는 갖춰졌지만 아직 아무것도 부르지 않는 상태다.** 마이그레이션의 산출물은 **순수 추가**라서, 지금 그대로 빌드해도 기존 동작이 하나도 바뀌지 않는다.

**남은 것은 "언제 원스토어 쪽을 쓸 것인가" 하나이고, 이것은 개발자가 정한다.** 앱마다 결제 진입 구조가 다르고(액티비티·뷰모델·DI 컨테이너·싱글턴), 어느 마켓 빌드를 어떻게 굽는지도 개발사 사정이다.

**안내가 기본이다.** 해달라고 하면 그때 넣는다 — 기존 코드를 고치는 일이라 임의로 하지 않는다.

## 무엇을 안내하나

진단에서 이미 찾아 둔 것을 **파일과 줄 번호로** 낸다. 설명만 하면 사용자가 다시 찾아야 한다.

| 무엇 | 어디서 온 것 |
|---|---|
| 결제창을 띄우는 자리 **전부** | 진단의 `launchBillingFlow` 호출부 목록 |
| 결제 연결을 시작·해제하는 자리 | 기존 매니저의 `startConnection`·`endConnection` 을 부르는 자리 |
| 미처리 구매를 회수하는 자리 | 기존 코드가 `queryPurchasesAsync` 를 부르는 시점 |

세 자리 모두 **원스토어 쪽에도 같은 것이 필요하다.** 특히 회수는 빠뜨리기 쉬운데, **후처리하지 않은 구매는 일정 기간 뒤 자동 환불된다.**

## 분기 조건 — 둘 중 하나

### ① 이미 마켓을 가르는 빌드 설정이 있으면 그것을 쓴다

`productFlavors` 로 마켓별 빌드를 굽고 있으면 대개 `buildConfigField` 로 구분자를 두고 있다. **새로 만들지 말고 있는 것을 읽어 쓴다.**

```kotlin
// 프로젝트가 이미 쓰는 구분자를 그대로 읽는다
private val useOneStore = !BuildConfig.IS_GOOGLE
```

**진단에서 이런 필드를 찾으면 그것을 제안하고 확인받는다.** 빌드 설정을 새로 만들지 않는 것이 이 방식의 값어치다.

### ② 없으면 설치 출처로 판별한다

빌드가 하나뿐이면 **어느 스토어에서 설치됐는지**를 런타임에 본다. 원스토어 SDK 가 이 판별을 제공한다 — `StoreEnvironment.getStoreType(context)` 이 `ONESTORE` · `VENDING`(구글 플레이) · `ETC` · `UNKNOWN` 을 돌려준다.

**`StoreType` 은 `StoreEnvironment` 의 중첩 타입이다.** import 는 `com.gaa.sdk.base.StoreEnvironment` 하나뿐이고, 상수는 그 아래에서 찾는다. 연결 코드는 기존 파일에 들어가므로 import 를 함께 낸다.

```kotlin
import com.gaa.sdk.base.StoreEnvironment

// 한 번만 판별해 보관한다 — 부를 때마다 다시 묻지 않는다
private val useOneStore =
    StoreEnvironment.getStoreType(context) == StoreEnvironment.StoreType.ONESTORE
```

> [!warning] 공개 문서의 예시를 그대로 옮기지 않는다
> 개발 가이드의 Kotlin·Java 예시는 `StoreType.ONESTORE` 를 import 없이 쓰고 `getStoreType()` 을
> 인자 없이 부르는데, **`sdk-iap 21.04.00` 에서는 둘 다 컴파일되지 않는다**(2026-09-14 실측 —
> `Unresolved reference 'StoreType'` · `No value passed for parameter`). 위 형태를 쓴다.

**`UNKNOWN`·`ETC` 는 원스토어가 아니므로 `useOneStore` 가 `false` 다** — 아래 경고 그대로 기존 결제로 간다.

> [!warning] 설치 출처를 직접 읽는 코드를 손으로 쓰지 않는다
> `PackageManager` 로 설치 출처를 읽는 옛 방식은 API 30 에서 대체돼 **최신 컴파일 SDK 에서는
> 컴파일부터 실패한다.** 위 `StoreEnvironment.getStoreType` 이 그 처리를 이미 담고 있다 —
> 패키지명 접두어를 손으로 비교하는 코드를 만들지 말고 이것을 쓴다.

> [!warning] `UNKNOWN` 은 반드시 기존 결제로 보낸다
> 사이드로드·명령줄 설치·일부 서드파티 설치기에서는 설치 출처 정보가 없어 `UNKNOWN` 이 온다.
> **이때 원스토어로 태우면 안 된다** — 마이그레이션 전 동작과 달라지고, 구글 플레이로 배포된
> 빌드라면 정책상 문제가 되는 쪽이다. 위 코드처럼 **원스토어일 때만** 새 경로로 가고 나머지는
> 전부 기존 경로로 두는 형태가 안전하다.

## 세 자리를 어떻게 잇나 — 쓸 쪽만 연결한다

**양쪽을 다 연결해 두지 않는다.** 원스토어 매니저의 `start()` 는 서비스 연결과 상품 조회를 시작하는데, 원스토어 앱이 없는 기기에서는 연결에 실패한다. 동작이 깨지지는 않지만 **쓰지도 않을 쪽의 실패 로그가 쌓여 진짜 문제를 가린다.** 회수도 마찬가지다.

**분기 조건은 위 ①·② 중 고른 것이고, 어느 쪽이든 이름은 `useOneStore` 하나로 둔다.** 그래야 세 자리가 같은 모양이 된다.

```kotlin
// 시작 — 앱이 결제를 준비하는 자리
if (useOneStore) oneStorePurchaseManager.start() else /* 기존 연결 호출 그대로 */

// 결제창
if (useOneStore) {
    oneStorePurchaseManager.launchPurchase(activity, oneStoreProductId, productType)
} else {
    // 기존 호출 그대로
}

// 회수 — 액티비티 onResume
if (useOneStore) oneStorePurchaseManager.onResumed() else /* 기존 회수 호출 그대로 */
```

- **해제는 양쪽 다 불러도 된다.** 시작하지 않은 매니저의 `release()` 는 아무 일도 하지 않는다. 분기를 하나 줄이는 쪽이 실수가 적다
- **회수를 빠뜨리지 않는다.** 결제창을 띄우는 자리만 잇고 끝내기 쉬운데, **후처리하지 않은 구매는 일정 기간 뒤 자동 환불된다.** 원스토어 쪽은 `onResumed()` 가 그 일을 한다
- 기존 코드가 연결·회수를 한 클래스에 묶어 두었으면 **그 클래스 안에서 갈라도 된다.** 어디서 가를지는 개발자가 정한다

## 상품 ID 를 어느 쪽으로 넘기나

**결제창을 띄울 때는 원스토어 상품 ID 를 넘긴다.** 지급할 때 앱이 원래 쓰던 ID 로 되돌리는 것은 리스너가 이미 하고 있다(`references/api-mapping.md`).

## 계정 식별자·구독 업그레이드를 쓰던 앱

둘 다 **결제창을 띄우는 자리에서** 넘긴다. 매니저가 선택 인자로 받는다.

```kotlin
// 계정 식별자를 쓰던 앱 — 기존에 setObfuscatedAccountId 로 넘기던 값을 그대로
oneStorePurchaseManager.launchPurchase(
    activity, oneStoreProductId, productType,
    developerPayload = accountKey,
)

// 구독 등급 변경 — 기존에 setSubscriptionUpdateParams 를 쓰던 자리
oneStorePurchaseManager.launchPurchase(
    activity, newOneStoreProductId, ProductType.SUBS,
    oldPurchaseToken = currentSubscription.purchaseToken,
    prorationMode = PurchaseFlowParams.ProrationMode.IMMEDIATE_WITH_TIME_PRORATION,
)
```

- **이전 구매 토큰은 `queryPurchases` 로 얻는다** — 기존 코드가 이전 토큰을 얻던 자리와 같은 성격이다
- **정산 방식을 숫자로 옮기지 않는다.** 상수 이름으로 쓴다 — 값 체계가 달라 리터럴을 옮기면 조용히 다른 모드가 된다(`api-mapping.md` 값 충돌 ④)
- **계정 식별자에 평문 사용자 값을 넣지 않는다** — 구매 데이터에 실려 다닌다. 기존 코드가 해시를 쓰고 있었으면 그대로 쓴다

## 두 결제 SDK 가 한 빌드에 들어가는 것에 대해

**그 자체는 문제가 아니다.** 구글 플레이 결제 정책은 **행위 기준**이다 — 디지털 상품 결제를 실제로 어디로 태웠는지를 본다. 바이너리에 어떤 라이브러리가 들어 있는지에 대한 조항이 없고, 다른 앱스토어에 배포하는 것 자체를 허용한다고 명시한다.

- **지켜야 하는 것은 행위다.** 구글 플레이로 배포된 빌드가 디지털 결제를 다른 결제로 태우면 그때가 위반이다. 위 `UNKNOWN` 규칙이 이것 때문이다
- **구글 플레이 결제 라이브러리의 최소 버전 요건은 그대로 걸린다.** 다른 라이브러리가 전이 의존으로 낮은 버전을 끌어와도 비준수로 잡히므로, 이식 후 `dependencies` 로 버전이 내려가지 않았는지 확인한다

## 두 결제를 아예 분리하고 싶으면

컴플라이언스 요구 등으로 **구글 플레이 빌드에 원스토어 SDK 가 들어가는 것 자체를 막아야 하면** 빌드 분기(product flavor)로 소스셋을 가르는 방법이 있다.

**이 절차는 그것을 대신 해 주지 않는다.** 빌드 변형 체계는 `applicationId`·서명·버전 코드·리소스 값까지 걸려 있어 개발사만 정할 수 있고, 기존 변형이 있으면 차원이 곱해진다. 필요하면 아래만 알린다.

- 원스토어 전용 소스셋(`src/onestore/`)을 만들고 매니저·리스너를 그쪽으로 옮긴다
- 의존성을 `onestoreImplementation` 으로 좁힌다
- 매니페스트 `<queries>` 도 그 소스셋의 매니페스트로 옮긴다
- **기존 빌드 변형의 설정은 건드리지 않는다.** 새 변형이 무엇을 물려받을지는 개발사가 정한다
