# 진단: "안 된다"에서 원인까지

증상만 받았을 때 무엇을 확보하고 무엇으로 가르는지를 담는다.
**증상만 들고 코드를 읽기 시작하지 않는다.**
원인이 코드 밖(기기·계정·개발자센터·에디터 상태)인 경우가 많아서, 읽어서는 나오지 않는 것을 계속 읽게 된다.

## 0. 어디서 안 되는지부터 가른다

| 어디서 | 먼저 볼 것 |
|---|---|
| **에디터에서 아무 일도 안 일어난다** | 정상이다. 원스토어 결제는 Android 기기에서만 돈다. 매니저가 `원스토어 결제는 Android 기기에서만 동작합니다` 경고를 남긴다 |
| 에디터·빌드에서 컴파일 오류 | 아래 1절 |
| Gradle 단계에서 빌드가 깨진다 | 아래 2절 |
| 기기에서 결제가 안 된다 | 아래 3절. 로그부터 확보한다 |

## 1. 컴파일 오류

| 오류 | 원인 | 고칠 것 |
|---|---|---|
| `CS0246` `PurchaseClientImpl`·`IPurchaseCallback`·`OneStoreAuthClientImpl`을 찾을 수 없다 | 그 타입들은 `#if UNITY_ANDROID || !UNITY_EDITOR` 안에 있어서, 에디터의 빌드 대상이 Android가 아니면 없다 | 게임 코드가 그 타입을 직접 쓰면 같은 조건으로 감싼다. 배치한 매니저만 쓰면 이 오류는 나지 않는다 |
| `CS0104` `ResponseCode`가 모호하다 | `OneStore.Purchasing`과 `OneStore.Auth`에 같은 이름이 있다. 기기용 빌드에서만 난다 | 결제 쪽을 별칭(`using PurchaseResponse = global::OneStore.Purchasing.ResponseCode;`)으로 쓴다 |
| 어셈블리 정의 안의 코드에서 매니저를 찾을 수 없다 | 플러그인과 매니저는 `Assembly-CSharp`에 있고, 어셈블리 정의 안의 코드는 그것을 참조할 수 없다 | 매니저를 부르는 코드를 어셈블리 정의 밖에 둔다 |
| `OneStoreLicenseKey`를 찾을 수 없다 | 매니저만 배치하고 키 파일을 빠뜨렸다 | `license-key.cs.txt`를 같은 폴더·같은 네임스페이스로 배치한다 |

**에디터에서 컴파일돼도 기기용 빌드가 된다는 뜻이 아니다.**
`#if UNITY_ANDROID && !UNITY_EDITOR` 안의 코드는 APK를 빌드할 때 처음 컴파일된다.
그래서 "에디터에서는 되는데 빌드가 안 된다"는 코드 문제일 수 있다.

## 2. Gradle·빌드 단계

**먼저 "배치한 결제 코드 문제가 아니다"라고 말한다.**
이 단계의 오류는 대개 빌드 설정과 의존성 문제라서, 매니저를 뒤지며 시간을 쓰지 않게 한다.

| 증상 | 원인 | 고칠 것 |
|---|---|---|
| `Resolution Failed` · `could not enable Jetifier … without Custom Gradle Properties Template` | `gradleTemplate.properties`가 없거나 토글이 꺼져 있다 | `setup.md`의 템플릿 파일과 토글 셋을 갖춘 뒤 다시 해석한다 |
| 해석은 끝났는데 `mainTemplate.gradle`에 `sdk-iap`가 없다 | 배치 모드에서 `MenuForceResolve`를 불렀다. 해석이 예약만 되고 끝났다 | `setup.md`의 임시 스크립트(`ResolveSync`)로 다시 해석한다 |
| `Could not resolve com.onestorecorp.sdk:sdk-iap` | 네트워크나 저장소 설정 문제다 | Maven Central에 접근되는지 본다. 프로젝트의 `settings.gradle` 템플릿이 `mavenCentral()`을 빼지 않았는지 본다 |
| `Duplicate class com.gaa.sdk…` | SDK가 두 번 들어갔다(직접 넣은 aar와 EDM4U가 받은 것) | `Assets/Plugins/Android/` 아래에 원스토어 aar가 따로 있는지 찾아 알린다. 지우는 것은 묻고 한다 |
| C++ 컴파일 단계가 진단 없이 끝나고 로그에 `137`이 여러 번 찍힌다 | IL2CPP 컴파일 프로세스가 강제 종료됐다(메모리 부족 등). 결제 코드와 무관하다 | 같은 빌드를 다시 돌린다. 반복되면 다른 프로그램을 닫고 돌린다 |

## 3. 기기에서 결제가 안 될 때

### 로그부터 확보한다

배치한 매니저는 Development Build에서 진행 상황을 `[OneStoreIAP]` 머리말로 남긴다.
Unity의 로그는 logcat의 `Unity` 태그로 나온다.

```bash
adb logcat -s Unity | grep OneStoreIAP
```

Windows 명령 프롬프트에서는 `grep` 대신 `findstr OneStoreIAP`를 쓴다.
**릴리즈 빌드에서는 경고만 남는다.**
진행 로그가 필요하면 Development Build로 다시 빌드해 달라고 한다.

### 로그로 가른다

| 마지막으로 찍힌 것 | 뜻 | 다음 |
|---|---|---|
| 아무것도 없다 | 매니저가 만들어지지 않았거나 `Start()`가 불리지 않았다 | 게임 연결을 본다. `Start() 를 먼저 부르세요` 경고가 있으면 호출 순서 문제다 |
| `원스토어 공개키가 설정되지 않았습니다` 예외 | 키 파일이 비어 있다 | 공개키를 받아 인코딩해 채운다 |
| `setup failed` | 원스토어 서비스에 연결하지 못했다 | `<queries>` 누락, 원스토어 서비스 미설치를 본다. 코드는 응답 코드 표로 해석한다 |
| `no products for …` | 상품 조회가 빈 목록이다 | 상품 ID가 개발자센터와 글자 그대로 같은지, 판매 중인지, 앱의 패키지명이 개발자센터 앱과 같은지 묻는다 |
| `login required` | 원스토어 로그인이 필요하다 | 게임이 `OnLoginRequired`에서 `LaunchLoginFlow()`를 부르는지 본다. `sign-in succeeded`와 `reconnect` 뒤에도 조회가 다시 `login required`면, 원스토어 앱에서 로그인 상태를 확인하고 구매를 한 번 시도해 보게 한다(실기에서 결제창을 거친 뒤 풀렸다. 원인은 확정하지 못했다) |
| `is not in ProductIds, skipped` | 게임의 상품 목록에 없는 구매다(같은 앱의 다른 상품) | 그 상품을 파는 것이 맞으면 `ProductIds`에 넣는다. 아니면 정상 동작이다 |
| `setup failed code=6` | 원스토어 서비스 연결이 정의되지 않은 오류로 실패했다 | 테스트 환경이 별도 네트워크 연결을 요구하는지, 원스토어 앱이 최신인지 묻는다 |
| `launchPurchase: …` 뒤에 결과가 없다 | 결제창이 떴는지로 가른다. 먼저 그것을 묻는다 | 안 떴으면 연결 문제다. 떴는데 결과가 없으면 `purchase result not received` 경고와 회수 조회 결과를 본다 |
| `purchase failed code=7` | 이미 보유한 상품이다 | 그 상품이 소비성이면 소비 누락이다. 영구성 상품·구독이면 정상 동작이다 |
| `purchase failed code=1002` 계열 | 서명 검증 실패다 | 다른 앱의 공개키를 넣었는지 본다. 키는 앱마다 다르다 |
| `handlePurchase: … consumable=False` | 소비성 상품인데 승인으로 갔다 | `ConsumableProductIds`에 그 상품이 있는지 본다 |

응답 코드의 뜻은 `../onestore-iap/references/sdk-context.md`의 「응답 코드」 표가 원본이다(Unity 플러그인의 `ResponseCode`와 값이 같다).

## 4. 코드로는 알 수 없는 것: 묻는다

- 개발자센터에 상품이 등록돼 있고 판매 중인가
- 테스트하는 원스토어 계정이 테스트 ID로 등록돼 있는가(개발자센터 → In-App 정보 → 결제 테스트)
- 빌드한 APK의 패키지명과 서명이 개발자센터 앱과 같은가
- 기기에 원스토어 서비스가 설치돼 있고 로그인돼 있는가
- 결제창이 떴는가, 떴다면 어디까지 진행했는가

## 답하는 형식

원인 · 재현 조건 · 수정(코드 포함) · 참고 문서 네 부분으로 답한다.
판정 근거가 된 로그 줄을 인용한다.
추정을 답으로 내지 않는다.
직접 확인할 수 있는 것(빌드 오류 문구, 프로젝트 파일)은 직접 확인하고, 할 수 없는 것(기기 로그)은 명령과 재현 절차를 주고 결과를 받는다.
