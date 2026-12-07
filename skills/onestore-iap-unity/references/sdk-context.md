# 원스토어 Unity 플러그인 레퍼런스

Unity 플러그인의 C# API와, 매니저 설계에 걸리는 플러그인 동작을 담는다.
상품 타입의 뜻·소비와 승인 규칙·응답 코드·검증·테스트처럼 네이티브 SDK와 같은 개념은 옆 번들의 원문을 읽는다(아래 「공통 개념」).

## 기준 버전과 원천

| 무엇 | 값 |
|---|---|
| Unity 플러그인 | `v1.3.4` (릴리스 자산 `integrated-inapp-v1.3.4.unitypackage`) |
| 결제 SDK (Gradle로 받는다) | `com.onestorecorp.sdk:sdk-iap:21.04.00` (의존성 `sdk-auth:1.2.2`) |
| EDM4U (패키지에 동봉) | `1.2.187` |
| 공개 가이드의 개발 버전 | Unity `2022.3.62f3` |
| 실측한 Unity | `2022.3.62f3` · `6000.3.10f1` (둘 다 디버그 APK 빌드까지) |

- 가이드: <https://onestore-dev.gitbook.io/dev/tools/billing/v21/unity>
- 플러그인 소스와 릴리스: <https://github.com/ONE-store/unity_plugins>
- 1.1.x에서 1.2.0으로 올리기: <https://onestore-dev.gitbook.io/dev/tools/billing/v21/unity/mig>

**가이드 예제가 아니라 플러그인 소스의 시그니처를 따른다.**
가이드 예제는 아래 표처럼 인자·반환형·문법이 소스와 다른 곳이 있어서, 그대로 옮기면 컴파일이 깨지거나 콜백을 놓친다.

## 가이드 예제와 소스가 다른 곳

| 가이드 표기 | `v1.3.4` 소스 | 따를 것 |
|---|---|---|
| `purchaseData.Acknowledged()` | `bool Acknowledged { get; }` | 프로퍼티로 읽는다 |
| `AcknowledgePurchase(purchaseData)` | `AcknowledgePurchase(PurchaseData, ProductType)` | 상품 유형을 함께 넘긴다. `ALL`·`null`이면 실패 콜백이 온다 |
| `OnAcknowledgeSucceeded(PurchaseData)` | `OnAcknowledgeSucceeded(PurchaseData, ProductType)` | 두 인자로 구현한다 |
| `LaunchUpdateOrInstallFlow()` | `LaunchUpdateOrInstallFlow(Action<IapResult>)` | 결과 콜백을 받는다 |
| `List purchases` · `List productDetails` | `List<PurchaseData>` · `List<ProductDetail>` | 제네릭으로 쓴다 |
| `QueryProductDetails(items.AsReadOnly(), …)` | 첫 인자가 `ReadOnlyCollection<string>` | `List<string>`에서 `AsReadOnly()`로 넘긴다 |
| `LaunchSignInFlow({signInResult} => …)` | `LaunchSignInFlow(Action<SignInResult>)` | 람다 문법으로 쓴다. 가이드의 중괄호는 문법 오류다 |
| `StoreCode`는 `RetrieveProducts()` 뒤에 쓸 수 있다 | 플러그인에 `RetrieveProducts()`가 없다. 연결 성공 뒤 비동기로 채워진다 | 연결 뒤에도 비어 있을 수 있다고 보고 읽는다 |
| `PurchaseData.RecurringState()` | `int RecurringState { get; }` | 월정액(`AUTO`)은 신규 생성이 중단돼 다루지 않는다 |

## 공개 API

네임스페이스는 `OneStore.Purchasing`(결제)·`OneStore.Auth`(로그인)·`OneStore.Common`(로그·설치 스토어 판별)이다.

| 무엇 | 시그니처 | 결과가 오는 곳 |
|---|---|---|
| 생성 | `new PurchaseClientImpl(string licenseKey)` | Android가 아니면 `PlatformNotSupportedException` |
| 연결 | `Initialize(IPurchaseCallback)` · `EndConnection()` | 연결 실패는 `OnSetupFailed` |
| 상품 조회 | `QueryProductDetails(ReadOnlyCollection<string>, ProductType)` | `OnProductDetailsSucceeded(List<ProductDetail>)` · `OnProductDetailsFailed` |
| 구매 내역 조회 | `QueryPurchases(ProductType)` (`INAPP`·`SUBS`·`AUTO`) | `OnPurchaseSucceeded(List<PurchaseData>)` · `OnPurchaseFailed` |
| 구매 | `Purchase(PurchaseFlowParams)` | `OnPurchaseSucceeded` · `OnPurchaseFailed` (취소는 코드 1) |
| 구독 변경 | `UpdateSubscription(PurchaseFlowParams)` + `SetOldPurchaseToken` · `SetProrationMode` | 구매와 같다 |
| 소비 | `ConsumePurchase(PurchaseData)` | `OnConsumeSucceeded(PurchaseData)` · `OnConsumeFailed` |
| 승인 | `AcknowledgePurchase(PurchaseData, ProductType)` | `OnAcknowledgeSucceeded(PurchaseData, ProductType)` · `OnAcknowledgeFailed` |
| 구독 관리 화면 | `LaunchManageSubscription(PurchaseData 또는 null)` | 콜백 없음 |
| 설치·업데이트 | `LaunchUpdateOrInstallFlow(Action<IapResult>)` | 인자 콜백 |
| 로그인 | `new OneStoreAuthClientImpl().LaunchSignInFlow(Action<SignInResult>)` | 인자 콜백 |
| 복구 신호 | `OnNeedLogin()` · `OnNeedUpdate()` | 응답 코드 10·11이면 원래의 실패 콜백 대신 이리로 온다 |

`PurchaseFlowParams.Builder`의 필수 값은 `SetProductId`·`SetProductType`이다.
`SetQuantity`는 관리형 상품에만 쓴다.
`SetGameUserId`·`SetPromotionApplicable`은 원스토어 사업 담당과 사전 협의한 경우에만 쓴다고 가이드가 적는다.
`SetProrationMode`는 `OneStoreProrationMode` 열거형을 받는다(`IMMEDIATE_WITH_TIME_PRORATION = 1` · `IMMEDIATE_AND_CHARGE_PRORATED_PRICE = 2` · `IMMEDIATE_WITHOUT_PRORATION = 3` · `DEFERRED = 4`).

`ProductType`은 문자열 `inapp`·`subscription`·`auto`·`all`이고, `ProductType.Get(string)`이 같은 정적 인스턴스를 돌려준다.
`ProductDetail`의 가격은 `price`(문자열)·`priceCurrencyCode`·`priceAmountMicros`로 오고, 구독은 `subscriptionPeriodUnitCode`·`subscriptionPeriod`가 함께 온다.
`PurchaseData.PurchaseState`는 `PURCHASED = 0` · `CANCEL = 1` · `REFUND = 2`다.

**결제 응답 코드 이름 `ResponseCode`는 `OneStore.Auth`에도 있다.**
두 네임스페이스를 함께 `using`하면 기기용 빌드에서만 모호한 참조 오류(`CS0104`)가 난다.
배치되는 매니저는 결제 쪽을 별칭으로 쓴다.

## 에디터와 다른 플랫폼

`PurchaseClientImpl`·`IPurchaseCallback`·`IPurchaseExtensions`·`OneStoreAuthClientImpl`·`JniHelper`는 `#if UNITY_ANDROID || !UNITY_EDITOR`로 감싸여 있다.
그래서 에디터의 빌드 대상이 Android가 아니면 이 타입들이 없다.
에디터에서 Android 대상이라도 생성자가 `PlatformNotSupportedException`을 던진다.
`PurchaseData`·`ProductDetail`·`ProductType`·`IapResult`·`ResponseCode`는 감싸여 있지 않아 어디서나 컴파일된다.

**에디터 컴파일이 통과해도 기기용 코드가 컴파일된다는 뜻이 아니다.**
에디터는 `UNITY_EDITOR`가 정의된 채로 컴파일하므로, `#if UNITY_ANDROID && !UNITY_EDITOR` 안의 코드는 APK를 빌드할 때 처음 컴파일된다.

## 매니저 설계에 걸리는 플러그인 동작

줄 번호는 `v1.3.4`의 `Purchase/Runtime/Scripts/PurchaseClientImpl.cs` 기준이다.

1. **구매 내역 조회 결과에는 상품 유형이 없고, 빈 결과도 온다.**
   조회 결과(762~783행)는 목록이 비어 있어도 `OnPurchaseSucceeded`를 부르고, 새 구매 결과(739~744행)는 목록이 비면 부르지 않는다.
   그래서 조회를 한 유형씩 차례로 걸면, 빈 목록을 포함해 어느 조회의 결과인지 가려진다.
   성공한 `SUBS` 조회 목록에 없는 구독은 보유 중이 아니다.
   조회가 실패했을 때를 "보유한 것이 없다"로 해석하면 정상 사용자의 혜택이 끊긴다.
2. **같은 유형의 조회가 진행 중이면 새 조회는 콜백 없이 버려진다**(304~307행).
3. **구매 내역 조회가 끝나면 구매 진행 표시가 지워진다**(764행).
   결제창이 떠 있는 동안 조회를 걸면, 다음 구매 요청이 중복 검사를 통과해 버린다.
4. **구매가 진행 중이면 다른 구매 요청은 `RESULT_ERROR`(6)로 실패한다**(334~340행).
5. **승인 성공 뒤의 내부 재조회에 빈틈 둘이 있다**(843~854행, 923~932행).
   재조회 목록에서 대상을 찾지 못하면 성공 콜백도 실패 콜백도 오지 않는다.
   재조회가 일반 오류로 실패하면 `OnAcknowledgeSucceeded`가 `purchase`가 `null`인 채로 불릴 수 있다.
6. **연결이 끊긴 응답(`1007`)은 실패 콜백을 부르지 않는다**(965~968행).
   그 요청을 기다리던 쪽은 영원히 기다리게 된다.
7. **로그인·업데이트가 필요하면 원래의 실패 콜백 대신 `OnNeedLogin`·`OnNeedUpdate`가 불린다**(954~973행).
   진행 중이던 조회·구매의 결과는 오지 않는다.
8. **콜백은 메인 스레드에서 `OneStoreDispatcher`의 `Update`가 꺼내 실행한다**(`Common/Runtime/Scripts/OneStoreDispatcher.cs`).
   디스패처는 첫 씬 로드 전에 스스로 만들어지고 `DontDestroyOnLoad`라서 씬을 바꿔도 살아 있다.
   앱이 백그라운드에 있는 동안 도착한 결과는 쌓여 있다가 복귀 뒤에 전달된다.
9. **영수증 원문과 서명이 기본 설정에서도 로그에 찍힌다.**
   `OneStoreLogger.Verbose`는 `_logLevel >= 2`일 때 출력하는데 기본값이 4라서 항상 출력되고, `Warning`·`Error`는 레벨과 상관없이 출력한다(`Common/Runtime/Scripts/OneStoreLogger.cs`).
   그래서 `Purchase/Runtime/Scripts/Internal/IapHelper.cs` 99행(구매 목록을 파싱할 때 영수증 원문과 서명)이 릴리즈 빌드에서도 logcat에 남는다(2026-10-01 실기 확인).
   같은 파일 108행과 `Purchase/Runtime/Scripts/PurchaseData.cs` 68행은 영수증 파싱이 실패했을 때 영수증 원문을 찍는다.
   플러그인 파일은 고치지 않으므로 스킬이 막을 수 없다.
   릴리즈 점검에서 이 사실을 알리고, 게임 전체 로그를 끌지(`Debug.unityLogger.logEnabled`)는 개발자가 정한다.
10. **구매 내역 조회는 같은 앱에 등록된 다른 상품까지 돌려준다**(2026-10-01 실기 확인).
    게임의 상품 목록에 없는 구매를 지급·승인하면 사용자는 돈을 내고 아무것도 받지 못한다.
11. **백그라운드 로그인이 성공해도 구매 내역 조회가 `RESULT_NEED_LOGIN`(10)을 낼 수 있다**(2026-10-01 실기 관찰).
    결제 클라이언트를 다시 만들어도 같았고, 결제창을 한 번 거친 뒤 풀렸다.
    원인은 확정하지 못했다.
    로그인 전에 만든 결제 클라이언트를 그대로 쓰는 것은 피한다(공개 샘플도 로그인에 성공한 뒤 클라이언트를 만든다).

배치되는 매니저(`purchase-manager.cs.txt`)가 1~8·10·11을 처리한다.
목록에 없는 상품은 지급 신호도 승인도 하지 않고 건너뛰고, 로그인·설치에 성공하면 결제 클라이언트를 다시 만든다.
조회와 구매를 한 번에 하나씩 보내고, 응답이 없는 요청은 시간이 지나면 정리하고, 승인 뒤 구매 데이터가 없으면 회수 조회로 확인한다.
매니저를 고치는 요청을 받으면 이 절의 어느 항목이 깨지는지 먼저 본다.

## 개발 옵션과 로그

- `onestore:dev_option` meta-data는 연동할 스토어 앱을 고르는 개발용 스위치다(`onestore_00` 대한민국 기본값 · `onestore_01` 싱가포르·타이완 · `onestore_02` 미국 · `onestore_03` ONE Billing Lab).
  가이드가 배포 빌드에서 반드시 제거하라고 적는다.
- `OneStoreLogger.SetLogLevel(int)`은 개발 단계에서 로그를 자세히 보는 스위치다(2 VERBOSE ~ 6 ERROR, 기본 4 INFO).
  가이드가 배포 빌드에서 삭제하라고 적는다.
  다만 위 9번처럼 플러그인의 `Verbose` 로그는 기본값(4)에서도 출력되므로, 이 호출을 지워도 영수증 로그는 남는다.
- `StoreEnvironment.GetStoreType()`(`OneStore.Common`)은 설치한 스토어를 `UNKNOWN 0` · `ONESTORE 1` · `VENDING 2` · `ETC 3`으로 알려 준다.
  `onestore:dev_option`이 있으면 무조건 `ONESTORE`로 답한다.

## 공통 개념: 옆 번들 원문을 읽는다

아래는 네이티브 SDK와 같은 개념이라 사본을 두지 않는다.
`../onestore-iap/references/sdk-context.md`의 해당 절을 읽는다.
그 문서의 클래스·메서드 이름(`PurchaseClient`·`consumeAsync` 등)은 네이티브 API라서 Unity 코드에 쓰지 않는다.
Unity에서 쓰는 이름은 이 문서의 「공개 API」가 원본이다.

| 개념 | 그 문서의 절 |
|---|---|
| 상품 타입의 뜻과 월정액(`AUTO`)을 회수에서 빼지 않는 이유 | 「상품 타입」 |
| 관리형 상품이 곧 소비성 상품이 아닌 이유 | 「관리형 상품이 곧 소비성 상품은 아니다」 |
| 응답 코드 전체와 할 일 | 「응답 코드」 |
| 후처리·서명 검증·서버 검증을 가르는 법, 중복 지급 방지 | 「결제 완결과 검증」과 그 아래 절 |
| 공개키를 어디서 얻고 어떻게 보관하나 | 「공개키」 · 「키 보관」 |
| 테스트 ID 등록과 테스트 절차 | 「테스트 (릴리즈 전)」 |
