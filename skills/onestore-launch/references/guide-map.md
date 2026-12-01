# 원스토어 개발자 가이드 링크 맵

원본: https://onestore-dev.gitbook.io/dev (전체 목차: https://onestore-dev.gitbook.io/dev/llms.txt)
이 파일에는 링크만 둔다. 내용은 항상 원문을 열어 확인한다.

## AI로 출시하기
- 개요: https://onestore-dev.gitbook.io/dev/ai/intro
- IAP SKILL (설치·사용법): https://onestore-dev.gitbook.io/dev/ai/iap-skill
- Web SDK SKILL (설치·사용법): https://onestore-dev.gitbook.io/dev/ai/web-sdk-skill

## 회원
- 회원가입 (회원구분: 대한민국 개인개발자·개인사업자·법인사업자 / 대한민국 외 개인개발자·사업자): https://onestore-dev.gitbook.io/dev/docs/member/sign-up
- 기본정보 (회원구분별 입력 항목): https://onestore-dev.gitbook.io/dev/docs/member/info/basic-info
- 정산정보 (유료 판매 필수, 유형별 서류): https://onestore-dev.gitbook.io/dev/docs/member/info/settlement-info
- 세금정보: https://onestore-dev.gitbook.io/dev/docs/member/info/tax-info
- 회원전환: https://onestore-dev.gitbook.io/dev/docs/member/change

## 상품 등록과 관리
- 신규로 앱 등록하기 (서비스 구분, OS, 패키지 네임): https://onestore-dev.gitbook.io/dev/docs/apps/register-app
- AI Game 가이드: https://onestore-dev.gitbook.io/dev/docs/apps/register-app/ai-game
- Android 상품관리: https://onestore-dev.gitbook.io/dev/docs/apps/product/android
- Web 상품관리 (제약사항): https://onestore-dev.gitbook.io/dev/docs/apps/product/web
- Windows 상품관리 (제약사항): https://onestore-dev.gitbook.io/dev/docs/apps/product/windows
- Android 판매정보 (아이콘·스크린샷 규격): https://onestore-dev.gitbook.io/dev/docs/apps/product/android/app-info
- Android 바이너리 (서명키, 대한민국 외 배포 요건): https://onestore-dev.gitbook.io/dev/docs/apps/product/android/binary
- 가격정보 (유료 판매 조건): https://onestore-dev.gitbook.io/dev/docs/apps/product/monetization/price-info
- 연령등급: https://onestore-dev.gitbook.io/dev/docs/apps/product/common-info/age-rating
- 라이선스 관리: https://onestore-dev.gitbook.io/dev/docs/apps/product/common-info/license
- 수익화 (가격정보, In-App 정보, 인앱 광고): https://onestore-dev.gitbook.io/dev/docs/apps/product/monetization
- In-App 정보: https://onestore-dev.gitbook.io/dev/docs/apps/product/monetization/inapp
- 인앱 광고 (IAA): https://onestore-dev.gitbook.io/dev/docs/apps/product/monetization/iaa
- 검증 요청하기: https://onestore-dev.gitbook.io/dev/docs/apps/request-for-review
- 배포관리: https://onestore-dev.gitbook.io/dev/docs/apps/distribution-management

## 검증·정산
- 상품 검증 가이드라인: https://onestore-dev.gitbook.io/dev/docs/review/one-store-review-guideline
- 정산안내: https://onestore-dev.gitbook.io/dev/docs/payment
- 서비스 이용료율: https://onestore-dev.gitbook.io/dev/docs/payment/service_fee
  - 대한민국 (원플레이 웹게임 요율 별도): https://onestore-dev.gitbook.io/dev/docs/payment/service_fee/korea
  - 대한민국 외: https://onestore-dev.gitbook.io/dev/docs/payment/service_fee/global
- 원스토어 결제 정산 (통화·송금 일정): https://onestore-dev.gitbook.io/dev/docs/payment/payment_type/onestore
- 국가/지역 세금 정보 (서비스 제공 국가): https://onestore-dev.gitbook.io/dev/docs/payment/tax_information
- 국가/지역별 배포 FAQ (PC 배포, Windows 결제 문의): https://onestore-dev.gitbook.io/dev/help/faq/global

## SDK
- 인앱결제 SDK V21: https://onestore-dev.gitbook.io/dev/tools/billing/v21
- 웹게임 Web SDK: https://onestore-dev.gitbook.io/dev/tools/web-sdk
  - 사전준비 (iframe 허용, 구독 미지원): https://onestore-dev.gitbook.io/dev/tools/web-sdk/pre

## 문서 간 차이 (2026-10-11 확인)
GitBook 문서끼리 내용이 다른 곳이다. 이 주제가 나오면 두 문서를 함께 밝히고 devhelper 확인을 권한다. GitBook이 정정되면 이 절을 지운다.
- 판매 국가: 세금정보 페이지는 "대한민국, 싱가포르, 타이완, 미국에서 서비스"라고 쓰고, 국가/지역 세금 정보의 서비스 제공 국가 목록과 국가/지역별 지원 통화 페이지는 그 밖의 100개 이상 국가를 나열한다. 특정 국가 판매 여부는 지원 통화 페이지의 국가 목록을 함께 보여준다.
  - https://onestore-dev.gitbook.io/dev/docs/member/info/tax-info
  - https://onestore-dev.gitbook.io/dev/docs/payment/tax_information
  - https://onestore-dev.gitbook.io/dev/docs/payment-1
- 정산정보 메뉴 경로: 정산정보 페이지는 `계정 설정 > 회원정보 > 정산정보`, 2025.05.28 업데이트는 `계정설정 > 계정관리 > 정산정보`.
  - https://onestore-dev.gitbook.io/dev/help/release/2025_release/202505
- Windows: Windows 상품관리는 "대한민국만, 무료 게임만", 국가/지역별 배포 FAQ의 'PC 배포 여부' 옵션은 "대한민국 제외 글로벌 사용자에게 판매". 둘의 관계는 문서에 없다.

## 문의
- devhelper@onestore.net
