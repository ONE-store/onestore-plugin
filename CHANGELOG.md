# 변경 이력

## 1.0.1

- 출시 안내를 ONEconsole 동작에 맞게 보완했습니다. 판매정보 필수 항목, 인앱상품 등록 전 준비, ONEconsole 화면에서 직접 할 일(외부결제 설정, Web 실행 URL)을 안내합니다.

## 1.0.0

- 첫 공개 버전입니다. 지원 환경은 Claude Code와 Codex입니다.
- 출시 안내 스킬 `onestore-launch`: 상황에 맞는 출시 순서, 출시 전 점검, 검증 반려 대응을 안내합니다.
- SDK 스킬 4종: 안드로이드 인앱결제(`onestore-iap`), 구글 플레이 결제 앱에 원스토어 결제 추가(`onestore-iap-migrate`), Unity 인앱결제(`onestore-iap-unity`), 웹게임 Web SDK(`onestore-web-sdk`).
- ONEconsole MCP와 개발자 가이드 MCP를 함께 연결합니다. ONEconsole은 원스토어 개발자 계정으로 로그인합니다.
- 검증 요청, 배포 적용(판매 시작), 가격·배포 국가 변경 등은 내용을 보여 준 뒤 승인한 경우에만 실행합니다. 배포 적용은 실행 직전에 AI 도구의 확인 창이 한 번 더 뜹니다.
