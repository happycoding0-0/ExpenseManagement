# PF: 예정된 지출

PF는 Personal Finance의 약자입니다.

모바일 기준의 예정 지출 관리 앱입니다. 최초 실행 시 등록된 항목은 없으며 합계는 `₩0`입니다. 앱에는 예시 지출을 넣지 않습니다.

## 현재 화면

실제 Android 에뮬레이터에서 촬영한 초기 상태입니다. 등록된 지출은 없습니다.

| 메인 | 펼친 카드 |
| --- | --- |
| <img src="docs/screenshots/01-main.png" alt="Main 화면, 예정 지출 합계 0원" width="240"> | <img src="docs/screenshots/02-main-expanded.png" alt="예정 지출 카드를 펼친 빈 상태" width="240"> |

| 지출 관리 | 지출 등록 |
| --- | --- |
| <img src="docs/screenshots/03-management-empty.png" alt="등록 항목이 없는 지출 관리 화면" width="240"> | <img src="docs/screenshots/04-add-empty.png" alt="빈 지출 등록 화면" width="240"> |

## 화면

- 메인: 상단 `Main` 제목, 예정 지출 합계 카드, 카드 확장 시 최대 5건 표시, 관리 화면으로 가는 `+`
- 지출 관리: 저장된 항목 목록, 마지막 항목 뒤의 등록 `+`, 길게 눌러 수정/삭제
- 등록/수정: 이름, 금액, 결제 예정일 입력, 저장하지 않고 나갈 때 확인

메인과 지출 관리 화면 하단에는 흰색 라운드 네비게이션 바 자리만 있습니다. 아직 메뉴나 동작은 없습니다. 공통 컴포넌트는 `lib/widgets/app_navigation_bar.dart`에서 관리합니다.

상단 제목과 뒤로가기 표시 방식은 `lib/widgets/app_header.dart`에서 공통 관리합니다.

저장한 항목은 기기의 로컬 저장소에 보관합니다. 마지막 항목을 삭제하면 합계는 다시 `₩0`이 됩니다.

## 배치 기준

390×844 논리 픽셀을 모바일 디자인 기준점으로 사용합니다. 화면 크기는 고정하지 않으며 좌우 여백은 20, 최대 콘텐츠 너비는 480입니다. 관리 화면의 `+`는 목록 마지막에 놓여 항목 수에 따라 이동하고 함께 스크롤됩니다.

```powershell
flutter pub get
flutter run
```
