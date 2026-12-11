# 변경 이력

## 1.1.0

- 지원 환경에 Antigravity CLI와 Grok Build를 더했습니다. 설치·ONEconsole 로그인 방법은 README "설치"에 있습니다.
- 사용 기록: Claude Code·Antigravity CLI·Grok Build에서 플러그인이 켜진 세션이 시작될 때(하루 1건)와 원스토어 스킬이 실행될 때 사용 기록을 원스토어로 보냅니다. Antigravity CLI·Grok Build는 AI가 원스토어 스킬 파일을 읽을 때를 실행으로 보고, 같은 대화에서 같은 스킬은 1건만 보냅니다. 보내는 항목과 끄는 방법은 README "사용 기록"에 있습니다.
- 사용 기록을 보내지 않는 환경: Codex, CI, Amazon Bedrock·Google Vertex AI·Microsoft Foundry로 Claude Code를 쓰는 경우, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`를 설정한 경우.
- README: 구성 표에 사용 기록 훅을 추가하고 "사용 기록" 절을 새로 만들었습니다.
- 출시 안내를 보완했습니다. 새 앱을 등록하면 ONEconsole 화면에서 직접 할 일을 먼저 알리고, 출시 전 점검 결과에 ONEconsole에서 할 일을 따로 세어 보여 줍니다. 화면 작업만 남으면 점검을 반복하지 않고 할 일과 주소를 모아 안내합니다.

## 1.0.1

- 출시 안내를 ONEconsole 동작에 맞게 보완했습니다. 판매정보 필수 항목, 인앱상품 등록 전 준비, ONEconsole 화면에서 직접 할 일(외부결제 설정, Web 실행 URL)을 안내합니다.

## 1.0.0

- 첫 공개 버전입니다. 지원 환경은 Claude Code와 Codex입니다.
- 출시 안내 스킬 `onestore-launch`: 상황에 맞는 출시 순서, 출시 전 점검, 검증 반려 대응을 안내합니다.
- SDK 스킬 4종: 안드로이드 인앱결제(`onestore-iap`), 구글 플레이 결제 앱에 원스토어 결제 추가(`onestore-iap-migrate`), Unity 인앱결제(`onestore-iap-unity`), 웹게임 Web SDK(`onestore-web-sdk`).
- ONEconsole MCP와 개발자 가이드 MCP를 함께 연결합니다. ONEconsole은 원스토어 개발자 계정으로 로그인합니다.
- 검증 요청, 배포 적용(판매 시작), 가격·배포 국가 변경 등은 내용을 보여 준 뒤 승인한 경우에만 실행합니다. 배포 적용은 실행 직전에 AI 도구의 확인 창이 한 번 더 뜹니다.
