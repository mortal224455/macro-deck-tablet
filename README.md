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
이미 그 계정이 떠 있으면 종료하고, 아니면 다른 Claude 를 끄고 해당 계정으로 띄워 창을 앞으로 가져옵니다.
`-Account 0` 은 기본 프로필입니다.

## 개인정보 주의

저장소에 올리지 않는 것: 비공개 캘린더 주소, 기기 시리얼, PC 사용자 경로. `.gitignore` 에 관련 파일이 이미 들어 있습니다.

## 환경

Windows 10/11, PowerShell 5.1 이상, Macro Deck, (밝기 조절 시) Android platform-tools(ADB).
