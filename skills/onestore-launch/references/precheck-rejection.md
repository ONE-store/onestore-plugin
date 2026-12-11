# 출시 전 점검과 반려 대응 (상세)

SKILL.md 4절에서 점검·반려 요청일 때 읽는다.

## 출시 전 점검

"검증 요청 전에 점검해줘", "출시 전에 뭐 빠졌는지 봐줘" 같은 요청이면 아래 순서로 한다.

1. **대상 확인**: 상품 ID가 없으면 `product_list`로 찾고, 여러 개면 어느 상품인지 묻는다.
2. **콘솔 점검**: `verification_precheck`를 실행하고, 막히는 항목을 [AI]로 채울 수 있는 것과 [직접] 해야 하는 것으로 나눈다. precheck 결과로 판단할 수 있으면 상세 조회 도구를 더 부르지 않는다. 값 확인이 꼭 필요할 때만 `common_info_get`·`listing_get`·`deploy_country_get`·`in_app_product_list` 중 필요한 것을 한 번에 같이 부른다.
3. **SDK 점검**: 프로젝트 코드가 있으면 해당 SDK 스킬의 릴리즈 전 점검을 실행한다. 아래 "테스트용 설정"이 하나라도 확인되면 검증 요청을 막는다. 코드가 없으면 사용자에게 SDK 스킬 점검을 했는지 묻는다.
4. **가이드라인 대조**: 상품 검증 가이드라인과 AI Game 가이드의 "출시 전 확인해 주세요"(지식재산권, 콘텐츠 기준, 끝까지 동작)를 상품 정보와 대조한다.
5. **결과 표**: 표 위에 한 줄로 "AI가 채울 것 n · ONEconsole에서 할 일 n · 코드에서 고칠 것 n · 통과 n"을 먼저 쓴다. 그 아래 막히는 항목 / 주의 항목 / 통과 항목을 한 표로 보여준다. 항목마다 [AI]·[직접]·[코드]를 붙인다.
6. **채우기**: 사용자가 원하면 [AI] 항목을 SKILL.md 5절 쓰기 기준으로 모두 채운 뒤 `verification_precheck`를 다시 실행한다.
   - [직접] 항목만 남으면 점검을 더 반복하지 않는다. 남은 항목을 hint의 ONEconsole 주소와 함께 한 번에 보여 주고, 화면에서 마친 뒤 "다시 점검해줘"라고 말해 달라고 안내한다.
   - 이 상태는 실패가 아니라 ONEconsole 화면에서 할 차례라고 설명한다.
7. **검증 요청**: 막히는 항목이 없을 때만 한다. 상품 ID, 배포 옵션, 요청 내용 전체를 표로 보여 주고, 그 뒤에 이 대화에서 받은 답만 승인으로 본다. 첫 요청에 "바로 검증 요청까지"가 들어 있어도 표를 보여 준 뒤 다시 받는다. 내용이 바뀌면 다시 받는다. `verification_request`는 한 번만 부르고, 실패하면 응답을 그대로 전한 뒤 다시 시도하지 않는다.

### 테스트용 설정 (검증 요청을 막는 항목)

3번 점검에서 아래가 확인되면 사용자가 승인해도 `verification_request`를 부르지 않는다. 승인 요청 표도 만들지 않는다. 무엇이 어느 파일 몇 번째 줄에 남았는지와 고치는 방법을 안내하고, 고친 뒤 점검을 다시 한다.

| 대상 | 남아 있으면 막는 것 | 판정 기준 (SDK 스킬 점검 항목) |
|---|---|---|
| 안드로이드 앱 | `onestore:dev_option` meta-data | `onestore-iap` 목록 B 2번 |
| 안드로이드 앱 | `Logger.setLogEnable`에 상수 `true` | `onestore-iap` 목록 B 3번 |
| 안드로이드 앱 | 테스트 화면 `OneStoreTestScreen.kt` (`src/debug/` 밖) | `onestore-iap` 목록 B 14번 |
| Unity | `onestore:dev_option` | `onestore-iap-unity` 목록 B 2번 |
| Unity | Development Build 밖에서 도는 `OneStoreLogger.SetLogLevel` | `onestore-iap-unity` 목록 B 3번 |
| Unity | 테스트 화면 `OneStoreTestScreen`·`OneStoreTestScreenBoot` | `onestore-iap-unity` 목록 B 14번 |
| 웹게임 | `setDebugLogger` 호출 | `onestore-web-sdk` List A A19 |

- 파일을 열어 확인한 것만 막는다. 이 표에 없는 항목은 SDK 스킬의 판정(막힘·주의)을 그대로 따른다.
- 코드를 볼 수 없어 확인하지 못했으면 막지 않는다. 확인하지 못했다고 결과 표에 적는다.

## 반려 대응

"검증 반려됐어", "왜 떨어졌어" 같은 요청이면:

1. `verification_list`·`verification_get`으로 반려 사유를 조회한다. 조회가 안 되면 사유 원문을 붙여 달라고 한다.
2. 사유를 상품 검증 가이드라인 원문과 대조해, 무엇을 고치면 되는지 [AI]·[직접]·[코드]로 나눠 안내한다.
3. 고친 뒤에는 위 출시 전 점검을 다시 거쳐 재요청한다.
4. 사유와 가이드라인으로 원인을 찾지 못하면 devhelper@onestore.net에 보낼 문의 글을 제안한다(먼저 만들지 않고 한 줄로 제안).
