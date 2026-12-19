# macro-deck-tablet

안드로이드 태블릿을 [Macro Deck](https://macrodeck.org) 보조 화면으로 쓰는 Windows 환경용 스크립트 모음입니다.

- 구글 캘린더 일정 위젯
- Claude 데스크톱 앱 계정 전환 키
- 태블릿 밝기 조절 등 버튼 설정 메모

## 구성

```
scripts/
  gcal_agenda.ps1      구글 캘린더(ICS) -> 앞으로 5일 일정 텍스트
  claude-switch.ps1    Claude 데스크톱 앱 계정(프로필) 전환 토글
docs/
  macro-deck-buttons.md  각 버튼/자동화 설정값 (기기 시리얼·경로는 자리표시자)
```

## 필수 프로그램: Claude Profile Switcher

`claude-switch.ps1` 은 **Claude Profile Switcher** 가 만들어 둔 계정 프로필(`%LOCALAPPDATA%\ClaudeProfiles\Account N`)과
설정 파일(`settings.json`)을 사용합니다. 이 프로그램이 없으면 `-Account N` 전환이 동작하지 않습니다.

- 만든 사람이 배포하는 Windows 용 단독 실행 파일(`ClaudeProfileSwitcher-x64.exe`, MIT 라이선스)입니다.
- 배포처로 보이는 저장소: <https://github.com/Piwqust/claude-switcher/releases> (이 저장소에는 실행 파일을 넣지 않았습니다. 직접 받아서 쓰세요)
- 서명되지 않은 파일이라 Windows SmartScreen 경고가 뜰 수 있습니다. 출처를 확인한 뒤 실행하세요.

사용 순서:

1. Claude Profile Switcher 를 설치하고 계정을 추가합니다. 추가한 순서대로 `Account 2`, `Account 3` … 프로필이 생깁니다.
2. 각 계정에서 Claude 에 한 번 로그인해 둡니다.
3. 아래 "설치" 단계로 넘어갑니다.

> `-Account 0`(기본 프로필)은 이 프로그램 없이도 동작합니다. 단, 다른 계정이 떠 있을 때 구분하는 기준이 `ClaudeProfiles\Account` 폴더 이름이므로 프로필 폴더 이름을 바꾸지 마세요.

## 설치

1. 두 스크립트를 `%LOCALAPPDATA%\MacroDeckTablet\` 에 복사합니다.
2. 버튼과 자동화 설정은 [docs/macro-deck-buttons.md](docs/macro-deck-buttons.md) 를 따라 Macro Deck 에서 만듭니다.

## 구글 캘린더 일정 위젯

`gcal_agenda.ps1` 은 구글 캘린더의 **비공개 iCal 주소**를 받아 일정을 텍스트로 만듭니다.

1. 구글 캘린더 설정에서 "비공개 주소(iCal 형식)"를 복사합니다.
2. `%LOCALAPPDATA%\MacroDeckTablet\gcal_ics_url.txt` 에 그 주소를 **한 줄로** 저장합니다.
   이 주소를 아는 사람은 캘린더를 볼 수 있으므로 저장소나 스크린샷에 노출하지 마세요.
3. Macro Deck 자동화로 15분마다 실행하고 출력 변수를 `gcal_agenda` 로 지정합니다.

출력 예:

```
----- 12/18(금) -----
  일정 없음
----- 12/19(토) -----
  16:00 병원 예약
----- 12/20(일) -----
  13:00 팀 회의
  종일 가족 모임
```

- 반복 일정(RRULE), 제외 날짜(EXDATE), 수정된 개별 일정, 취소된 일정, 종일 일정을 처리합니다.
- 제목은 12자까지 보이고 넘으면 `…` 로 줄입니다.
- 갱신에 실패하면 마지막 성공 결과에 `(갱신 실패)` 를 붙여 보여 줍니다. 오류 내용은 `gcal_agenda_error.txt` 에 남습니다.
- 매개변수: `-Days`(기본 5), `-MaxLines`(기본 24), `-TestFile`(로컬 .ics 로 테스트).

로컬 테스트:

```powershell
.\scripts\gcal_agenda.ps1 -TestFile .\sample.ics
```

## Claude 계정 전환

`claude-switch.ps1 -Account N` 은 `%LOCALAPPDATA%\ClaudeProfiles\Account N` 프로필로 Claude 를 실행하는 토글입니다.
Claude Profile Switcher 로 만든 프로필을 사용합니다. 이미 그 계정이 떠 있으면 종료하고, 아니면 다른 Claude 를 끄고 해당 계정으로 띄워 창을 앞으로 가져옵니다.
`-Account 0` 은 기본 프로필입니다.

## 개인정보 주의

저장소에 올리지 않는 것: 비공개 캘린더 주소, 기기 시리얼, PC 사용자 경로. `.gitignore` 에 관련 파일이 이미 들어 있습니다.

## 환경

Windows 10/11, PowerShell 5.1 이상, Macro Deck, Claude Profile Switcher(계정 전환 키), (밝기 조절 시) Android platform-tools(ADB).
