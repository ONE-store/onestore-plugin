# 점검 항목

두 가지 목록이다.
**둘 다 읽기만 한다.**
점검하면서 파일을 고치지 않는다.

## 목록 A. 연동 상태 진단 (doctor)

"지금 어디까지 됐고 다음에 무엇을 하나"에 답한다.
표로 보고하고 권장하는 다음 한 걸음을 적는다.

**판정은 넷 중 하나로만 적는다.**

| 판정 | 언제 |
|---|---|
| **있음** | 프로젝트 파일에서 확인했다 |
| **없음** | 프로젝트 파일에서 확인했고 없다 |
| **해당 없음** | 조건이 성립하지 않아 필요하지 않다 |
| **확인 필요** | 프로젝트 밖 정보가 있어야 판정된다. 무엇을 알려 주면 되는지 질문을 함께 적는다 |

"아마", "보통", "없어도 정상일 수 있다"로 흐리지 않는다.
코드로 판정할 수 없으면 무엇을 알려 주면 판정되는지 묻고, 질문은 표 아래에 모은다.

### 보고 형식

근거는 눌러서 열리는 링크로 적는다(형식의 원본은 `SKILL.md` 기본 규칙 5번이다).
아래 `NN`과 `/Users/me/game` 자리는 모양을 보여주는 것이고, 실제 줄 번호와 경로는 그 프로젝트의 파일을 읽어서 채운다.

```text
| 항목 | 판정 | 근거 |
|---|---|---|
| Player Settings 토글 | 없음 | [ProjectSettings.asset:NN](file:///Users/me/game/ProjectSettings/ProjectSettings.asset): useCustomMainGradleTemplate: 0 |
| 공개키 채움 | 없음 | [OneStoreLicenseKey.cs:NN](file:///Users/me/game/Assets/OneStoreIap/OneStoreLicenseKey.cs): Encoded 가 빈 배열 |
```

배치할 코드가 아직 없어 판정이 성립하지 않는 항목은 **해당 없음**으로 묶어 한 줄로 적는다.

| # | 확인할 것 | 확인 방법 | 없으면 |
|---|---|---|---|
| 0 | Unity 버전 | `ProjectSettings/ProjectVersion.txt`의 `m_EditorVersion` | 2022.3 미만이면 지원 범위 밖이라고 알린다 |
| 1 | 플러그인 모듈 | `Assets/OneStoreCorpPlugins/`의 `Common`·`Authentication`·`Purchase` | 시작 전 단계다. 플러그인부터 넣는다 |
| 2 | 플러그인 버전 | 결제 모듈의 SDK 버전: `Assets/OneStoreCorpPlugins/Purchase/Runtime/Scripts/Internal/Constants.cs`의 `Version`과 `Purchase/Editor/PurchaseDependencies.xml`의 `sdk-iap`. 플러그인 `README.md`의 버전 줄은 근거로 쓰지 않는다(공식 `v1.3.4` 패키지에도 `v1.3.3`으로 적혀 있다). 공개 최신 릴리스는 `https://api.github.com/repos/ONE-store/unity_plugins/releases/latest`의 `tag_name`으로 본다 | 프로젝트의 SDK 버전이 `21.04.00`(이 스킬이 확인한 `v1.3.4`의 값)이면 같음, 더 낮으면 낮음으로 적는다. 공개 최신이 `v1.3.4`보다 높으면 그 태그를 함께 적고 같음·낮음을 단정하지 않는다. 조회가 안 되면 "공개 최신 확인 못 함"으로 적고 추측하지 않는다. 올려 달라고 해도 직접 교체하지 않고 `setup.md` 1절대로 방법을 안내한다 |
| 3 | EDM4U | `Assets/ExternalDependencyManager/` 또는 `Packages/manifest.json`의 `com.google.external-dependency-manager` | 의존성이 해석되지 않는다. 둘 다 있으면 중복이라 알린다 |
| 4 | Player Settings 토글 셋 | `ProjectSettings/ProjectSettings.asset`의 `useCustomMainManifest`·`useCustomMainGradleTemplate`·`useCustomGradlePropertiesTemplate` | 템플릿이 있어도 빌드에 쓰이지 않는다 |
| 5 | 템플릿 파일 셋 | `Assets/Plugins/Android/`의 `AndroidManifest.xml`·`mainTemplate.gradle`·`gradleTemplate.properties` | 토글을 켰는데 파일이 없으면 빌드가 깨진다 |
| 6 | 매니페스트 `<queries>` | `Assets/Plugins/Android/AndroidManifest.xml`에서 `com.onestore.ipc.iap.IapService.ACTION` | Android 11 이상에서 원스토어 서비스를 찾지 못한다. 최우선 수정 |
| 7 | 의존성 해석 결과 | `mainTemplate.gradle`의 `Android Resolver Dependencies` 블록에 `com.onestorecorp.sdk:sdk-iap` | 해석이 안 됐다. SDK가 APK에 들어가지 않는다 |
| 8 | 매니저와 키 파일 | `OneStorePurchaseManager`와 `OneStoreLicenseKey` 클래스를 함께 찾는다. 없으면 플러그인 폴더 밖에서 `PurchaseClientImpl`·`IPurchaseCallback`을 쓰는 코드를 찾는다 | 둘 다 없으면 아직 배치되지 않았다. 매니저만 있고 키 파일이 없으면 컴파일이 깨진다. 스킬 매니저는 없고 플러그인 API를 직접 쓰는 코드가 있으면 **있음(자체 구현)** 으로 적고 그 파일을 근거로 단다. 이때 9~12번은 그 코드에서 같은 뜻의 자리(공개키 값 · 상품 ID · 소비 처리 · 콜백 연결)를 찾아 판정한다 |
| 9 | 공개키 채움 | `OneStoreLicenseKey`의 `Encoded`·`Mask`가 빈 배열인지 | 비어 있으면 `Start()`에서 예외가 나 결제가 시작되지 않는다 |
| 10 | 상품 ID 채움 | `YOUR_PRODUCT_ID` 검색 | 자리표시자가 남아 있다. 파는 상품을 전부 넣었는지도 묻는다(목록에 없는 상품의 구매는 매니저가 건너뛴다) |
| 11 | 소비성 지정 | 매니저의 `ConsumableProductIds` | 비어 있으면 모든 관리형 상품이 승인만 된다. 소비성 상품이 있는지 묻는다 |
| 12 | 게임 연결 | `OneStorePurchaseManager.IListener`를 구현한 클래스와 `Start()`·`Release()` 호출 | 배치만으로는 아무것도 돌지 않는다 |
| 13 | 어셈블리 정의 | `Assets/` 아래 `*.asmdef` | 없으면 해당 없음이다. 있으면 아래를 알린다 |
| 14 | Unity IAP 공존 | `Packages/manifest.json`의 `com.unity.purchasing`, 소스의 `UnityEngine.Purchasing` | 없으면 해당 없음이다. 있으면 아래를 알린다 |
| 15 | 빌드 스크립트의 설정 덮어쓰기 | `Editor` 폴더 스크립트에서 `PlayerSettings.Android`·`PlayerSettings.SetApplicationIdentifier`·`BuildPipeline.BuildPlayer` | 없으면 해당 없음이다. 있으면 Android 설정(minSdk·패키지명)은 그 스크립트의 값으로 판정한다 |
| 16 | 임시 스크립트 잔여 | `Assets/OneStoreSkillTemp/` | 없는 것이 정상이다. 있으면 지워도 된다고 알린다 |
| 17 | 개발 옵션 | `onestore:dev_option`, `OneStoreLogger.SetLogLevel` | 개발 중에는 있어도 된다. 릴리즈 점검에서 다시 본다 |

**13번이 있음이면 이렇게 알린다.**
플러그인에는 어셈블리 정의가 없어서 `Assembly-CSharp`에 들어가고, 어셈블리 정의 안의 코드는 `Assembly-CSharp`를 참조할 수 없다.
그래서 매니저를 부를 코드가 어셈블리 정의 안에 있으면 매니저를 쓸 수 없다.
매니저와 그것을 부르는 코드를 어셈블리 정의 밖에 두는 방법만 안내하고, 어셈블리 정의를 고치거나 플러그인에 새로 만들지 않는다.

**14번이 있음이면 진단 표 위에 이렇게 알린다.**
Unity IAP가 함께 있으면 그 패키지가 구글 플레이 결제 권한(`com.android.vending.BILLING`)을 병합 매니페스트에 넣는다(실측).
원스토어 결제를 더하는 데는 지장이 없지만, 어떤 빌드에서 어느 결제를 쓸지는 개발자가 정한다.
Unity IAP의 구글 결제 코드를 원스토어로 옮기는 일은 이 스킬이 하지 않는다고 함께 말한다.

## 목록 B. 릴리즈 전 점검

배포 전에 확인한다.
전부 실제로 사고가 나는 항목이다.

**점검 대상은 운영 코드다.**
스킬이 배치한 `OneStoreTestScreen`은 동작 확인용이라 일부러 운영 규칙을 어긴다(자동 후처리를 끄고, 상품을 지급하지 않는다).
그 파일 안의 결제 구현은 점검하지 않고, 14번(배포본에 남았는지)만 본다.

| # | 확인할 것 | 왜 문제가 되나 |
|---|---|---|
| 1 | 매니페스트에 `<queries>`가 있다 | 없으면 Android 11 이상에서 연결이 실패하고, 증상이 매니페스트 문제로 보이지 않는다 |
| 2 | `onestore:dev_option`이 없다 | 테스트용 스위치라 배포본에 들어가면 안 된다(가이드) |
| 3 | `OneStoreLogger.SetLogLevel` 호출이 없거나 Development Build에서만 돈다 | 가이드가 배포 빌드에서 삭제하라고 적는다. 판정과 함께, 플러그인이 기본 설정에서도 영수증 원문과 서명을 logcat에 찍는다는 것을 알린다(플러그인 동작이라 코드로 고칠 수 없다. 게임 전체 로그를 끌지는 개발자가 정한다) |
| 4 | 게임 코드의 로그에 구매 데이터가 없다 | `Debug.LogWarning`·`Debug.LogError`는 릴리즈에도 남는다. 여기에 `PurchaseToken`·`JsonReceipt`·`PurchaseData` 자체가 넘어가는 곳을 찾는다 |
| 5 | 공개키가 채워져 있고 평문 문자열이 없다 | 평문은 빌드 결과물에서 그대로 추출된다 |
| 6 | 운영 코드의 매니저가 `autoProcessPurchases`를 끄지 않았다 | 끈 채로 나가면 후처리가 돌지 않아 3일 뒤 전부 자동 환불된다(블로커) |
| 7 | 소비성 상품은 소비하고, 영구성 상품은 승인만 한다(`ConsumableProductIds`) | 영구성을 소비하면 재구매가 열리고, 소비성을 소비하지 않으면 재구매가 막힌다 |
| 8 | 매니저를 게임이 시작될 때 한 번 만들고, 씬이 바뀌어도 살아 있는 곳에 둔다 | 씬마다 새로 만들면 연결과 회수가 겹치고, 사라진 씬의 객체로 콜백이 간다 |
| 9 | 중복 지급을 막는 장치가 있다 | 이미 승인된 구매는 회수가 돌 때마다 `OnPurchaseCompleted`로 다시 들어온다. 누적 지급 상품이면 구매 토큰으로 확인한다 |
| 10 | `OnPurchaseCanceled`를 실패로 다루지 않는다 | 정상 취소에 오류 창을 띄우는 것은 흔한 불만이다 |
| 11 | `OnLoginRequired`·`OnUpdateRequired`에서 `LaunchLoginFlow()`·`LaunchUpdateOrInstallFlow()`로 이어진다 | 메시지만 띄우면 사용자가 해결할 방법이 없고, 그동안 결제 요청이 멈춰 있다 |
| 12 | 서버가 지급에 관여하면 영수증 검증이 개발사 서버에서 이뤄진다. 서버가 없으면 해당 없음 | 조작된 클라이언트의 "샀다"를 서버가 믿으면 무료 지급이 된다 |
| 13 | 개발자센터에 상품이 등록돼 있고, 테스트 ID로 샌드박스 테스트를 한 번 이상 했다 | 등록이 없으면 상품이 빈 목록으로 온다. 테스트 ID 미등록 계정으로 상용 환경에서 구매하면 실제로 과금된다 |
| 14 | 테스트 화면(`OneStoreTestScreen`)과 부트 파일(`OneStoreTestScreenBoot`)이 배포본에 없다 | 확인용 화면이라 운영 규칙을 어긴다. 띄우는 호출이 없어도 코드는 빌드에 남는다 |
| 15 | 임시 스크립트(`Assets/OneStoreSkillTemp/`)가 없다 | 에디터 전용이라 빌드에는 안 들어가지만, 남아 있으면 정리되지 않은 것이다 |
| 16 | 축소 빌드(Minify)를 쓰면 keep 규칙이 있다 | 플러그인 README가 직접 넣으라고 적는다 |
| 17 | 플러그인 파일을 고치지 않았다 | 고친 파일은 버전을 올리면 교체되어 수정이 사라지고, 그 수정에 기대던 코드가 깨진다. 공식 패키지와 대조하려면 같은 버전 패키지의 파일 해시와 비교한다 |

판정 어휘는 목록 A와 같다.
12·13번은 코드에서 연결 지점의 유무만 단정할 수 있고, 서버 검증·개발자센터 등록·테스트 수행은 프로젝트 밖이다.
그 부분은 질문으로 적는다.
12번은 먼저 "상품 지급을 게임에서 합니까, 개발사 서버에서 합니까?"를 묻고, 서버라는 답이 오면 그다음에 검증 여부를 묻는다.

14번은 처리 방법을 함께 제시한다.
위가 확실하고 아래로 갈수록 약하다.

1. **삭제**: 확인이 끝났으면 이것이 가장 확실하다.
2. **띄우는 호출을 `#if DEVELOPMENT_BUILD` 안에 둔다**: 릴리즈 빌드에서는 열리지 않지만 코드는 남는다.

### 보고 형식

**손댈 것이 있는 항목만 적는다.**
통과 항목은 `나머지 N항목 통과` 한 줄로 개수만 밝힌다.
순서는 블로커, 블로커는 아니지만 손볼 것, 확인 필요(질문으로 모아서), 통과 개수다.
블로커는 `<queries>` 누락, 공개키 미설정, 운영에서 자동 후처리 꺼짐, 후처리 누락이다.
