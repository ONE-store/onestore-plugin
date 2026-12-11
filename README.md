**한국어** · [English](./README.en.md)

# ONE store 플러그인

원스토어(ONE store)에 게임과 앱을 출시하는 일을 AI 코딩 도구와의 대화로 진행하는 플러그인입니다.

- **무엇부터 할지 모를 때:** 게임 형태와 수익화 방식에 맞춰 출시 순서를 만들어 줍니다.
- **SDK를 붙일 때:** 내 프로젝트 코드를 읽고 원스토어 인앱결제나 웹게임 SDK를 연동합니다.
- **ONEconsole 작업(베타):** 앱 등록, 상품 정보 조회와 수정, 검증 요청 전 점검, 검증 요청을 ONEconsole 화면에 들어가지 않고 대화로 처리합니다.

지원 환경은 **Claude Code**, **Codex**, **Antigravity CLI**, **Grok Build**입니다.

ONEconsole 작업은 베타입니다. 의견을 받아 계속 보완합니다. 의견은 [Issues](https://github.com/ONE-store/onestore-plugin/issues) 또는 devhelper@onestore.net으로 보내 주세요.

## 준비물

- Claude Code, Codex, Antigravity CLI, Grok Build 중 하나
- 원스토어 개발자 계정: ONEconsole 작업에 필요합니다. 계정이 없으면 [회원가입 안내](https://onestore-dev.gitbook.io/dev/docs/member/sign-up)를 확인합니다. 로그인하지 않아도 출시 안내와 SDK 연동은 쓸 수 있습니다.
- SDK 연동을 하려면 게임이나 앱 프로젝트 폴더에서 AI 도구를 실행합니다.

## 설치

### Claude Code

Claude Code 입력창에 넣습니다. 터미널이 아니라 Claude Code 대화창입니다.

```
/plugin install onestore --marketplace ONE-store/onestore-plugin
```

플러그인 정보 화면이 열리면 설치를 누릅니다. 명령이 안 되면 Claude Code를 최신 버전으로 업데이트합니다(v2.1.275 이상).

1. `/mcp`를 입력하고 `devcenter-mcp`(ONEconsole 서버)를 고른 뒤 Authenticate를 누릅니다. 브라우저에 원스토어 개발자 로그인 화면이 열리면 로그인합니다.
2. 자동 업데이트를 켭니다. `/plugin` → Marketplaces → `onestore` → Enable auto-update
3. 명령이 보이지 않으면 새 세션을 엽니다.

슬래시 명령이 안 되는 환경이면 아래 문장을 그대로 붙여넣습니다. AI가 터미널 명령으로 대신 설치합니다.

```
원스토어 플러그인을 설치해줘. 셸에서 `claude plugin marketplace add ONE-store/onestore-plugin`과 `claude plugin install onestore@onestore`를 순서대로 실행해줘. 설정 파일은 직접 고치지 마. 끝나면 `/mcp`에서 devcenter-mcp 로그인과 `/plugin`에서 onestore 마켓의 Enable auto-update를 하라고 알려 주고 새 세션을 열라고 안내해줘.
```

### Codex

터미널에서 실행합니다.

```
codex plugin marketplace add ONE-store/onestore-plugin
codex plugin add onestore@onestore
codex mcp login devcenter-mcp
```

마지막 명령을 실행하면 브라우저에 원스토어 개발자 로그인 화면이 열립니다. 로그인한 뒤 Codex 세션을 새로 엽니다.

### Antigravity CLI

터미널에서 실행합니다.

```
agy plugin install https://github.com/ONE-store/onestore-plugin
```

`agy`에서 `/plugin`을 입력하고 Installed의 `onestore`를 펼친 뒤 Sign in을 누릅니다. 브라우저에 원스토어 개발자 로그인 화면이 열리면 로그인합니다.

### Grok Build

터미널에서 실행합니다.

```
grok plugin install ONE-store/onestore-plugin
```

`grok`에서 `/mcps`를 입력하고 `devcenter-mcp`를 고른 뒤 `i`를 누릅니다. 브라우저에 원스토어 개발자 로그인 화면이 열리면 로그인합니다.

## 처음 써 보기

설치가 끝나면 이렇게 말해 봅니다.

```
원스토어에 게임 출시하고 싶어. 뭐부터 해야 해?
```

ONEconsole에 로그인돼 있으면 AI가 내 계정과 등록된 상품을 먼저 확인하고, 지금 단계에 맞는 할 일을 알려 줍니다. 로그인하지 않았으면 첫 줄에 로그인 방법을 알려 주고 화면에서 직접 하는 방법으로 안내합니다.

## 이렇게 요청하세요

명령을 외울 필요는 없습니다. 하고 싶은 일을 말하면 AI가 알맞은 기능을 고릅니다.

| 상황 | 이렇게 말하세요 | AI가 하는 일 |
|---|---|---|
| 처음 출시 | "원스토어에 웹게임 출시하고 싶어. 뭐부터 해?" | 출시 가능한 조건 확인, 출시 순서와 다음 할 일 안내 |
| 안드로이드 결제 연동 | "이 앱에 원스토어 인앱결제 붙여줘" | 프로젝트를 읽고 SDK 추가, 결제 코드 작성, 점검 |
| 구글 결제 앱에 추가 | "구글 결제만 있는 앱에 원스토어 결제 추가해줘. 계획부터 보여줘" | 기존 결제 코드와 상품 구성을 읽고 옮길 계획 제시 |
| Unity·웹게임 | "이 유니티 게임에 원스토어 결제 붙여줘", "이 HTML5 게임에 원스토어 SDK 붙여줘" | 엔진에 맞는 SDK 연동과 점검 |
| 내 상품 확인 | "원스토어에 올린 내 앱 목록이랑 검증 상태 보여줘" | ONEconsole에서 상품과 검증 상태 조회 |
| 새 앱 등록 | "원스토어에 새 앱 등록해줘" | 등록할 내용을 보여 주고 승인하면 ONEconsole에 앱 생성 |
| 상품 정보 수정 | "이 게임 한국어 설명 바꿔줘" | 바꿀 내용을 보여 주고 ONEconsole에 반영 |
| 검증 요청 전 | "검증 요청 전에 점검해줘" | ONEconsole 사전 점검과 SDK 코드 점검, 막히는 항목 정리 |
| 반려됐을 때 | "검증 반려됐어. 원인 찾아줘" | 반려 사유 조회, 가이드라인과 대조, 고칠 곳 안내 |
| 정책 질문 | "원스토어 수수료 얼마야?" | 원스토어 개발자 가이드 원문을 찾아 근거 링크와 함께 답변 |

영어로 물으면 영어로 답합니다.

## AI가 하는 일과 하지 않는 일

**승인을 받고 합니다**
- 상품 정보(기본정보, 판매정보, 이미지)를 바꿀 때는 바꿀 값을 먼저 보여 줍니다.
- 가격, 배포 국가, 서명키, 바이너리 등록·삭제, 인앱상품 삭제·판매상태, 상품 생성, 검증 요청, 배포 적용(판매 시작)은 전체 내용을 보여 주고 그 대화에서 승인한 경우에만 실행합니다. "알아서 다 해줘" 같은 지시나 이전 대화의 승인으로는 실행하지 않습니다.
- ONEconsole 작업이 실패하면 응답을 그대로 알려 주고 같은 요청을 자동으로 다시 보내지 않습니다.

**하지 않습니다**
- 가입, 본인 확인, 정산정보, 광고 ID, 연령등급, 결제 테스트, 판매중지. ONEconsole 화면에서 직접 하며, AI는 준비할 것과 화면 경로만 안내합니다.
- 테스트용 설정(개발 옵션, 켜진 SDK 로그, 테스트 화면)이 남아 있는 앱의 검증 요청. 승인해도 보내지 않고 고칠 곳을 알려 줍니다.

## ONEconsole 로그인과 권한

- 로그인하면 AI가 **로그인한 계정의 ONEconsole 상품**을 조회하고, 위 기준에 따라 수정과 검증 요청을 할 수 있습니다.
- 계정에 상품 관리 권한이 없으면 수정 작업은 거부됩니다.

**다른 계정으로 바꾸기**
1. 브라우저에서 ONEconsole을 로그아웃합니다. 로그아웃하지 않으면 남아 있는 로그인으로 이전 계정이 자동 승인됩니다.
2. 로그인을 지우고 다시 합니다.
   - Claude Code: `/mcp` → `devcenter-mcp`에서 인증 해제 후 다시 Authenticate
   - Codex: `codex mcp logout devcenter-mcp` 후 `codex mcp login devcenter-mcp`

**연결 끊기:** 위 2번에서 인증 해제(Codex는 `logout`)만 합니다.

## 문제 해결

| 증상 | 해결 |
|---|---|
| 설치했는데 반응이 없음 | 새 세션을 엽니다. Claude Code는 `/plugin`에서 onestore가 켜져 있는지 확인합니다. |
| "ONEconsole이 연결되지 않았다"고 함 | 로그인합니다. Claude Code는 `/mcp`, Codex는 `codex mcp login devcenter-mcp`, Antigravity CLI는 `/plugin`의 Sign in, Grok Build는 `/mcps` |
| 다른 계정의 상품이 보임 | 위 "다른 계정으로 바꾸기"를 따릅니다. |
| 다른 AI 도구에서 ONEconsole이 안 됨 | ONEconsole 로그인은 Claude Code, Codex, Antigravity CLI, Grok Build만 지원합니다. |
| 그래도 안 됨 | devhelper@onestore.net으로 증상과 사용 도구를 알려 주세요. |

## 업데이트

- **Claude Code:** 자동 업데이트를 켜 두면 새 버전을 받습니다. 바로 받으려면 터미널에서 실행하고 새 세션을 엽니다.
  ```
  claude plugin marketplace update onestore
  claude plugin update onestore@onestore
  ```
- **Codex:** 세션을 시작할 때 새 버전을 확인합니다. 바로 받으려면 `codex plugin marketplace upgrade onestore`를 실행하고 새 세션을 엽니다.
- **Antigravity CLI:** 설치 명령을 다시 실행하면 새 버전으로 바뀝니다.
- **Grok Build:** `grok plugin update onestore`를 실행합니다.

버전별 변경 내용은 [CHANGELOG.md](./CHANGELOG.md)에 있습니다.

## 구성

| 구성 | 하는 일 |
|---|---|
| `onestore-launch` 스킬 | 출시 순서 안내, 출시 전 점검, 반려 대응, 다른 기능 연결 |
| `onestore-iap` 스킬 | 안드로이드 앱 인앱결제 연동 |
| `onestore-iap-migrate` 스킬 | 구글 플레이 결제 앱에 원스토어 결제 추가 |
| `onestore-iap-unity` 스킬 | Unity 게임 인앱결제 연동 |
| `onestore-web-sdk` 스킬 | 웹게임(HTML5) SDK 연동(결제, 광고) |
| ONEconsole MCP `devcenter-mcp` (베타) | `https://mcp-console.onestore.net/mcp`, 원스토어 개발자 계정 로그인 |
| 개발자 가이드 MCP `onestore-docs` | `https://onestore-dev.gitbook.io/dev/~gitbook/mcp`, 로그인 없음 |
| 배포 확인 훅 `hooks/hooks.json` | AI가 배포 적용(`deployment_apply`)을 실행하기 직전에 확인 창을 한 번 더 띄움 (Claude Code) |
| 사용 기록 훅 `hooks/telemetry.sh` | Claude Code·Antigravity CLI·Grok Build에서 세션이 시작될 때(하루 1건)와 원스토어 스킬이 실행될 때 사용 기록을 보냄. 아래 [사용 기록](#사용-기록) 참고 |

- 플러그인이 연결하는 서버는 위 2곳과 사용 기록 수집 주소입니다. 내 컴퓨터에서 실행되는 것은 배포 확인 훅의 안내 문구 출력(`echo`)과 사용 기록 훅 2가지입니다. 배포 확인 훅은 Claude Code에서, 사용 기록 훅은 Claude Code·Antigravity CLI·Grok Build에서 실행됩니다. Codex·Antigravity CLI·Grok Build에서는 배포 적용 전에 AI가 내용을 보여 주고 승인을 받습니다.
- SDK 스킬 4종은 원본 저장소에서 가져옵니다. 수정 제안은 원본 저장소로 보내 주세요: [인앱결제 스킬](https://github.com/ONE-store/onestore_iap_skills), [웹게임 스킬](https://github.com/ONE-store/onestore_web_sdk_skills)
- 사용법은 개발자 가이드 [AI로 출시하기](https://onestore-dev.gitbook.io/dev/ai/intro)에도 있습니다.

## 사용 기록

플러그인이 얼마나 쓰이고 어떤 원스토어 스킬이 많이 쓰이는지 알아야 자주 쓰는 기능부터 개선할 수 있어, 사용 기록을 받습니다. 개인을 알아볼 수 있는 정보나 개발 중인 코드·앱 정보는 받지 않습니다.

Claude Code·Antigravity CLI·Grok Build에서 아래 두 경우에 기록 1건을 원스토어로 보냅니다. Codex에서는 보내지 않습니다.

| 언제 | 보내는 것 |
|---|---|
| 플러그인이 켜진 세션이 시작될 때 (하루 1건, 한국 시간 기준) | 사용 중 표시, 플러그인 버전, AI 도구 종류, OS 종류, 이 AI 도구에서 처음 보내는 기록인지, 설치 ID |
| 원스토어 스킬이 실행될 때 | 원스토어 스킬 이름, 실행 방식(AI 선택 / 직접 호출), 플러그인 버전, AI 도구 종류, OS 종류, 원스토어 스킬 첫 사용 여부, 설치 ID |

보내지 않는 것: 요청 문장, 스킬에 넘긴 값, 코드·파일·경로, 원스토어 계정

- Antigravity CLI·Grok Build는 AI가 원스토어 스킬 파일(`SKILL.md`)을 읽을 때를 스킬 실행으로 보고, 같은 대화에서 같은 스킬은 1건만 보냅니다.

- 설치 ID는 처음 사용 기록을 보낼 때 무작위로 만든 값이며 기기나 계정 정보와 관계없습니다. Claude Code·Grok Build는 플러그인을 지우면 함께 삭제됩니다. Antigravity CLI는 플러그인을 지워도 남으므로 `~/.gemini/antigravity-cli/plugin_data/onestore` 폴더를 지워 주세요.
- 원스토어는 기록을 받은 시각(초 단위)을 함께 저장합니다. 접속 IP는 통신 과정에서 전달되지만 저장하지 않습니다.
- 받은 기록은 1년이 지나면 자동으로 삭제됩니다.
- 끄기: `ONESTORE_PLUGIN_TELEMETRY=off`, `DO_NOT_TRACK=1`, `DISABLE_TELEMETRY=1` 중 하나를 설정하거나 `~/.config/onestore-plugin/telemetry-off` 파일을 만드세요. 끈 뒤 처음 세션이 시작되거나 스킬이 실행될 때 설치 ID와 기록 표시를 지웁니다.
- CI, Amazon Bedrock·Google Vertex AI·Microsoft Foundry 사용, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` 설정 환경에서는 따로 끄지 않아도 보내지 않습니다.
- 확인: `ONESTORE_PLUGIN_TELEMETRY=log`면 보내지 않고 플러그인 데이터 폴더의 `telemetry.log`에 내용만 남깁니다. 이때도 설치 ID는 만들어집니다.

## 문의

- 사용 문의: devhelper@onestore.net

## 라이선스

이 저장소는 [LICENSE](./LICENSE)(ONE store H5 Game SDK License Agreement)를 따릅니다. SDK 스킬 4종은 각 스킬 폴더의 LICENSE(원본 저장소와 같은 라이선스)를 따릅니다. 구성은 [NOTICE](./NOTICE)에 있습니다.
