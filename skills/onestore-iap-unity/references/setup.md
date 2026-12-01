# 플러그인 도입과 Android 빌드 설정

플러그인 패키지를 받아 넣고, Android 빌드 설정을 갖추고, 의존성을 해석하기까지의 절차다.
2026-10-01에 Unity `2022.3.62f3`과 `6000.3.10f1` 두 프로젝트에서 이 순서대로 디버그 APK 빌드까지 확인했다(macOS).
Windows 경로는 Unity의 기본 설치 구조로 적은 것이고 실측하지 않았다.

## 0. 시작 전에 확인한다

1. **Unity 에디터가 이 프로젝트를 열고 있지 않은지 확인한다.**
   열려 있으면 배치 모드가 같은 프로젝트를 열지 못하고, 에디터가 파일을 다시 쓰면서 바꾼 내용이 덮일 수 있다.
   열려 있으면 닫아 달라고 하고, 닫혔다는 답을 받은 뒤에 진행한다.
2. **Unity 버전을 확인한다.**
   `ProjectSettings/ProjectVersion.txt`의 `m_EditorVersion`이 그 프로젝트의 버전이다.
   2022.3 미만이면 지원 범위 밖이라고 알리고 진행할지 묻는다.
3. **그 버전의 Unity 설치 위치를 찾는다.**
   기본 위치는 macOS `/Applications/Unity/Hub/Editor/<버전>/`, Windows `C:\Program Files\Unity\Hub\Editor\<버전>\`다.
   없으면 설치 위치를 묻는다.
   Android Build Support 모듈이 없으면(아래 템플릿 폴더가 없으면) Unity Hub에서 그 버전에 모듈을 추가해 달라고 한다.

| 무엇 | macOS | Windows |
|---|---|---|
| Unity 실행 파일 | `<설치>/Unity.app/Contents/MacOS/Unity` | `<설치>\Editor\Unity.exe` |
| Android 플레이어 | `<설치>/PlaybackEngines/AndroidPlayer/` | `<설치>\Editor\Data\PlaybackEngines\AndroidPlayer\` |

## 1. 플러그인 패키지

### 받기와 확인

릴리스 API에서 자산의 크기와 SHA-256(`digest`)을 읽고, 받은 파일의 해시와 대조한다.

```bash
curl -sS https://api.github.com/repos/ONE-store/unity_plugins/releases/tags/v1.3.4
```

```bash
curl -sSL -o integrated-inapp-v1.3.4.unitypackage https://github.com/ONE-store/unity_plugins/releases/download/v1.3.4/integrated-inapp-v1.3.4.unitypackage
```

```bash
shasum -a 256 integrated-inapp-v1.3.4.unitypackage
```

`v1.3.4`의 값은 `707944ef350334db48b93dd078e9cd99ba70178e8756242600d94ae7115c8619`다.
**해시가 다르면 멈추고 알린다.**
받은 파일은 프로젝트 밖(임시 폴더)에 두고, 프로젝트에 넣지 않는다.
Windows에서는 `certutil -hashfile <파일> SHA256`으로 해시를 본다.

넣는 버전은 `v1.3.4`로 고정한다.
이 참고 파일이 해시를 아는 버전이 그것뿐이기 때문이다.
공개 최신 릴리스(`https://api.github.com/repos/ONE-store/unity_plugins/releases/latest`의 `tag_name`)가 `v1.3.4`보다 높으면, 이 스킬은 `v1.3.4`로 검증됐다는 것을 알리고 그대로 `v1.3.4`를 넣는다.
새 버전을 쓸지는 사용자가 정한다.

### 풀어서 넣기

`.unitypackage`는 tar.gz이고, 안에 항목마다 GUID 폴더가 있다.
폴더 안의 `pathname`이 배치 경로, `asset`이 내용, `asset.meta`가 메타 파일이다(폴더 항목에는 `asset`이 없다).
Unity의 가져오기와 같은 결과가 되도록, `pathname`대로 `asset`과 `asset.meta`를 옮긴다.

넣는 것과 빼는 것은 이렇다.

| 경로 | 넣나 | 이유 |
|---|---|---|
| `Assets/OneStoreCorpPlugins/Common/` | 넣는다 | 필수 모듈이다(플러그인 README) |
| `Assets/OneStoreCorpPlugins/Authentication/` | 넣는다 | 필수 모듈이다(플러그인 README) |
| `Assets/OneStoreCorpPlugins/Purchase/` | 넣는다 | 결제 |
| `Assets/OneStoreCorpPlugins/LICENSE` · `README.md` | 넣는다 | 라이선스 고지 |
| `Assets/OneStoreCorpPlugins/AppLicenseChecker/` | **넣지 않는다** | 이 스킬의 범위가 아니다(유료 앱의 라이선스 확인) |
| `Assets/ExternalDependencyManager/` | 프로젝트에 EDM4U가 없을 때만 넣는다 | 아래 |

**EDM4U가 이미 있으면 넣지 않는다.**
`Assets/ExternalDependencyManager/`가 있거나, `Packages/manifest.json`에 `com.google.external-dependency-manager`가 있으면 이미 있는 것이다.
가이드도 이미 쓰고 있으면 가져오기에서 체크를 해제하라고 적는다.
있는 버전이 `1.2.187`보다 낮으면 그 사실만 알리고, 올릴지는 사용자가 정한다(다른 플러그인이 같은 EDM4U를 쓰기 때문이다).

**이미 있는 파일은 덮어쓰지 않는다.**
같은 경로에 파일이 있으면 그 목록을 보여주고 멈춘다.
플러그인이 이미 있는 프로젝트를 올리는 일은 신규 도입과 다르다.
**올려 달라고 해도 스킬은 플러그인 폴더를 지우거나 교체하지 않는다.** 버전이 다르면 그 사실을 알리고 올리는 방법을 안내한다.

- 1.1.x에서 올리면 가이드의 업그레이드 절차(1.1.x에서 1.2.0으로는 옛 폴더 넷을 지우고 가져온다)를 안내한다.
- 1.2.0 이후 버전끼리는 공개 가이드에 따로 절차가 없다.
  Unity 에디터에서 새 패키지를 가져오고(`Assets > Import Package > Custom Package`), 끝나면 이 스킬의 진단을 다시 돌려 버전과 중복 파일을 보라고 안내한다.
- 함께 알릴 것은 셋이다.
  플러그인 파일을 고쳤으면 가져올 때 수정이 사라진다(목록 B 17번으로 먼저 확인한다).
  버전에 따라 에셋 GUID(`.meta`)가 바뀌어(`v1.3.3`에서 `v1.3.4`로도 바뀌었다), 폴더를 손으로 덮어쓰면 같은 스크립트가 둘 생길 수 있다.
  EDM4U가 패키지에 든 버전보다 낮으면 그 사실도 알린다(위 「EDM4U가 이미 있으면 넣지 않는다」).

스킬이 직접 교체하지 않는 이유는, 가져오기는 Unity가 GUID를 맞춰 처리해야 안전하고, 옛 파일 삭제와 사용자 수정의 유실은 되돌리기 어렵기 때문이다.

**넣은 플러그인 파일은 어떤 이유로도 고치지 않는다.**
버전을 올리면 같은 파일이 교체되면서 수정이 조용히 사라지고, 그 수정에 기대던 코드가 깨진다.
플러그인 동작이 부족해 보이면 매니저에서 해결하고, 안 되면 사용자에게 알린다.

macOS·Linux에서 푸는 예시다(`<패키지>`와 `<프로젝트>`는 실제 경로로 바꾼다).

```bash
work=$(mktemp -d) && tar -xzf <패키지> -C "$work" && for d in "$work"/*/; do p=$(head -1 "$d/pathname" | tr -d '\r'); case "$p" in Assets/OneStoreCorpPlugins/AppLicenseChecker*) continue;; esac; dest="<프로젝트>/$p"; if [ -f "$d/asset" ]; then [ -e "$dest" ] && { echo "이미 있음: $p"; continue; }; mkdir -p "$(dirname "$dest")"; cp "$d/asset" "$dest"; else mkdir -p "$dest"; fi; [ -f "$d/asset.meta" ] && cp "$d/asset.meta" "$dest.meta"; done
```

EDM4U를 빼야 하면 `case`에 `Assets/ExternalDependencyManager*) continue;;`를 더한다.
Windows 10 이상은 `tar`가 들어 있어 같은 방식으로 풀 수 있다.

Unity CLI의 `-importPackage`는 모듈을 고를 수 없어서 쓰지 않는다.

## 2. Android 빌드 설정

### 템플릿 파일

Player Settings의 커스텀 템플릿 토글만 켜서는 파일이 생기지 않는다.
**그 프로젝트 버전의 Unity 설치에서 기본 템플릿을 복사한다.**
다른 버전의 템플릿을 쓰면 자리표시자(`**APIVERSION**` 등)가 맞지 않아 빌드가 깨진다.

| 만들 파일 | 원본 |
|---|---|
| `Assets/Plugins/Android/mainTemplate.gradle` | `<Android 플레이어>/Tools/GradleTemplates/mainTemplate.gradle` |
| `Assets/Plugins/Android/gradleTemplate.properties` | `<Android 플레이어>/Tools/GradleTemplates/gradleTemplate.properties` |
| `Assets/Plugins/Android/AndroidManifest.xml` | `<Android 플레이어>/Apk/UnityManifest.xml`을 바탕으로 아래처럼 만든다 |

이미 있는 파일은 덮어쓰지 않는다.
매니페스트가 이미 있으면 `<queries>`만 더한다(없는 것만).

`gradleTemplate.properties`는 2022.3과 6000.3 모두에서 필요하다.
EDM4U가 Jetifier 설정을 이 파일에 써야 하고, 파일이 없으면 의존성 해석이 실패하기 때문이다(로그: `could not enable Jetifier … without Custom Gradle Properties Template`).

### 매니페스트

진입 액티비티는 `ProjectSettings/ProjectSettings.asset`의 `androidApplicationEntry`(Application Entry)로 고른다.
`1`이면 Activity, `2`이면 GameActivity다.
`3`(둘 다)이면 두 블록을 모두 남긴다.
그 줄이 없는 2022.3 이하 프로젝트는 Activity다.

Activity일 때:

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <!-- 원스토어 IAP SDK가 원스토어 서비스를 찾는 데 필요하다 -->
    <queries>
        <intent>
            <action android:name="com.onestore.ipc.iap.IapService.ACTION" />
        </intent>
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="onestore" />
        </intent>
    </queries>
    <application>
        <activity android:name="com.unity3d.player.UnityPlayerActivity"
                  android:theme="@style/UnityThemeSelector">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
            <meta-data android:name="unityplayer.UnityActivity" android:value="true" />
        </activity>
    </application>
</manifest>
```

GameActivity일 때는 `<activity>` 블록만 이렇게 바꾼다.

```xml
        <activity android:name="com.unity3d.player.UnityPlayerGameActivity"
                  android:theme="@style/BaseUnityGameActivityTheme">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
            <meta-data android:name="unityplayer.UnityActivity" android:value="true" />
            <meta-data android:name="android.app.lib_name" android:value="game" />
        </activity>
```

블록은 그 버전의 `UnityManifest.xml`에 있는 것을 우선한다(위는 6000.3과 2022.3의 원본이다).
`INTERNET` 권한과 런처 액티비티의 `android:exported="true"`는 넣지 않는다.
두 버전 모두 빌드가 병합 매니페스트에 자동으로 넣었다.
`onestore:dev_option`은 기본으로 넣지 않는다(국내 원스토어가 기본값이다).
해외 스토어나 ONE Billing Lab에서 테스트하는 경우에만 넣고, 배포 전에 지운다는 것을 함께 알린다.

### Player Settings 토글

`ProjectSettings/ProjectSettings.asset`에서 세 줄의 값을 `0`에서 `1`로 바꾼다.
에디터가 닫혀 있어야 한다(0번).

```text
  useCustomMainManifest: 1
  useCustomMainGradleTemplate: 1
  useCustomGradlePropertiesTemplate: 1
```

**다른 줄은 건드리지 않는다.**
고친 뒤 `git diff`로 바뀐 것이 이 세 줄뿐인지 확인한다.
Custom Gradle Settings·Custom Proguard 토글은 디버그 빌드에 필요하지 않았다.

### Proguard (축소 빌드를 쓸 때만)

Player Settings의 Minify(Release)가 켜져 있으면 keep 규칙을 넣는다.
플러그인 폴더의 `*-proguard.txt`는 빌드에 자동으로 들어간다는 근거가 없고, 플러그인 README는 아래 규칙을 직접 넣으라고 적는다.

```text
-keep class com.gaa.sdk.base.** { *; }
-keep class com.gaa.sdk.auth.** { *; }
-keep class com.gaa.sdk.iap.** { *; }
```

`Assets/Plugins/Android/proguard-user.txt`에 넣고 `useCustomProguardFile: 1`을 켠다.
이 규칙 없이 축소 빌드가 실제로 깨지는지는 실측하지 않았다.
축소 빌드를 쓰는 프로젝트면 릴리즈 APK에서 결제가 도는지 확인해 달라고 함께 알린다.

## 3. 의존성 해석

EDM4U가 `PurchaseDependencies.xml`을 읽어 `mainTemplate.gradle`에 `sdk-iap`를 넣는 단계다.
에디터의 `Assets > External Dependency Manager > Android Resolver > Force Resolve`와 같은 일이다.

### 임시 스크립트로 한다

**실행 전에 사용자에게 알리고 동의를 받는다.**
"의존성 해석을 위해 `Assets/OneStoreSkillTemp/Editor/`에 에디터 스크립트 하나를 넣고, 해석이 끝나면 폴더째 지웁니다"처럼 무엇을 넣고 언제 지우는지 말한다.
연동 작업을 요청받은 것은 이 동의가 아니므로, 알리고 바로 진행하지 않고 답을 기다린다.
동의하지 않거나 에디터를 닫을 수 없으면 아래 「사람에게 안내」로 간다.

1. `references/resolve-dependencies.cs.txt`를 `Assets/OneStoreSkillTemp/Editor/OneStoreSkillResolveDependencies.cs`로 복사한다(치환할 것이 없다).
2. 배치 모드로 실행한다.

```bash
<Unity 실행 파일> -batchmode -nographics -projectPath <프로젝트> -buildTarget Android -executeMethod OneStoreSkillResolveDependencies.Run -logFile <임시 폴더>/resolve.log
```

   끝날 때까지 기다린다(보통 몇 분). 백그라운드로 돌려 두고 응답을 끝내면 실행이 끊겨 임시 스크립트만 남을 수 있다.
3. 종료 코드가 `0`이면 성공, `1`이면 실패다.
   실패면 로그에서 `Resolution` 줄을 찾아 원인을 본다.
4. **성공이든 실패든 `Assets/OneStoreSkillTemp/`와 `Assets/OneStoreSkillTemp.meta`를 지운다.**
5. `mainTemplate.gradle`의 `// Android Resolver Dependencies Start` 블록에 `com.onestorecorp.sdk:sdk-iap:21.04.00`이 들어갔는지 확인한다.
   `ProjectSettings/AndroidResolverDependencies.xml`도 생긴다.

배치 모드의 `-executeMethod GooglePlayServices.PlayServicesResolver.MenuForceResolve`는 쓰지 않는다.
해석을 다음 에디터 갱신으로 미루고 바로 돌아오는데, 그 전에 에디터가 닫혀 오류 없이 아무 일도 일어나지 않는다.

플러그인을 넣은 직후 첫 실행에서 EDM4U가 자기 DLL을 켜는 단계가 먼저 돈다.
그 실행에서 임시 스크립트의 컴파일이 실패하면 같은 명령을 한 번 더 실행한다.

### 사람에게 안내

에디터를 열어 `Assets > External Dependency Manager > Android Resolver > Force Resolve`를 눌러 달라고 한다.
끝나면 알려 달라고 하고, 위 5번으로 결과를 확인한다.

### 해석 결과에 대해 알 것

EDM4U는 Custom Gradle Settings 토글이 꺼져 있어도, 빌드가 만드는 `settings.gradle`에 `mavenLocal()`을 넣는다.
순서가 `google()`·`mavenCentral()` 다음이라 Maven Central에 있는 버전은 Central에서 받는다.
같은 좌표의 다른 빌드가 로컬 Maven 저장소(`~/.m2`)에 있는 기기에서, Central에 없는 버전을 요청하면 그 빌드가 조용히 들어올 수 있다.
스킬은 플러그인이 선언한 버전을 바꾸지 않는다.

배치 모드로 Unity를 열고 나면 `ProjectSettings.asset`에 토글 세 줄 말고도 줄이 늘 수 있다(룬서클에서는 아이콘 배열 약 100줄).
Unity가 프로젝트 설정을 다시 저장하며 생긴 것이라 되돌리지 않는다.
진행 보고에 이 사실을 적어, 사용자가 diff에서 토글 외 변경을 보고 놀라지 않게 한다.

## 4. 빌드로 확인한다 (선택)

빌드는 사용자가 하는 것이 기본이다.
사용자가 빌드 확인까지 요청하면, 에디터의 Build 버튼이나 프로젝트의 빌드 스크립트로 Development Build APK를 만들어 달라고 한다.
빌드가 되면 결제 코드가 기기용으로도 컴파일된다는 뜻이다(에디터 컴파일은 기기용 코드 경로를 컴파일하지 않는다).
