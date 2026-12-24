# macro-deck-tools

[Macro Deck](https://github.com/Macro-Deck-App) 으로 안드로이드 태블릿을 **PC 보조 대시보드**로 쓰기 위해 만든 스크립트와 설정 모음입니다.
Windows 11 + 삼성 태블릿(SM-T385L, Android 9) + ADB 환경에서 만들어 실제로 쓰고 있습니다.

> 이 저장소는 **개인 설정의 참고용 내보내기**와 **스크립트**입니다. 설정 JSON 은 Macro Deck 의 import 파일이 아니라
> 어떤 위젯/자동화를 어떻게 만들었는지 보여 주는 문서에 가깝습니다. 자세한 내용은 아래 [설정 JSON 사용법](#설정-json-사용법) 참고.

## 만든 것

| 기능 | 설명 | 주요 파일 |
|---|---|---|
| 구글 캘린더 5일치 일정 버튼 | 구글 캘린더 비공개 iCal 주소를 15분마다 읽어 큰 글자 목록으로 표시. 반복/종일/시간대 처리 | `scripts/gcal/*` |
| Claude 계정 전환 버튼 | 계정(프로필)별 버튼. 실행 중이면 종료(토글), 아니면 다른 Claude 를 끄고 해당 계정을 실행해 앞으로 가져옴 | `scripts/claude-switch/*` |
| 태블릿 밝기·켜짐 관리 | 밝기 ± 버튼, 배터리에 따른 밝기, PC 사용 중이면 깨우고 오래 안 쓰면 끄기, 전원이 빠지면 끄기, PC 시작 시 ADB 연결을 기다려 켜기 | `scripts/tablet/*` |
| 시스템 모니터 | CPU P/E 코어 타워, RAM, SSD 읽기/쓰기, 메모리 TOP5, PC 가동시간, 속도 그래프, 이번 달 인터넷 사용량 | `scripts/system/*` |
| 썬더버드(포터블) 버튼 | 짧게 누르면 실행, 길게 누르면 종료 | `scripts/thunderbird/*` |
| 창 배치 / 항상 위 / 볼륨 / 음소거 / 날씨 / 메일 수 | PowerToys, 시스템 연동 위젯 | `macro-deck/widgets-*.json` |

## 폴더 구조

```
install.ps1                 새 PC 설치 도우미 (스크립트 복사, ADB 시리얼 감지, 설정 JSON 치환)
scripts/
  gcal/                     gcal_agenda.ps1 (일정 수집), setup_gcal.ps1 (주소 입력)
  claude-switch/            switch-claude-profile.ps1
  tablet/                   set-tablet-brightness.ps1, detect-pc-usage.ps1, wake-tablet.ps1
  system/                   mem-top5.ps1, net-month-usage.ps1
  thunderbird/              kill-tb.ps1, TB_KILL.BAT
macro-deck/
  automations.json          자동화 15개
  widgets-home.json         홈 폴더 위젯 25개
  widgets-tablet-folder.json  태블릿 밝기 폴더 위젯 4개
  variables.md              직접 만들어야 하는 변수 목록
```

## 새 PC에 설치하기 (중요: 백업만으로는 동작하지 않습니다)

Macro Deck 백업에는 **설정만** 들어 있고, 설정이 불러다 쓰는 **파일·프로그램·기기 정보**는 들어 있지 않습니다.
그래서 설정을 복원해도 아래가 없으면 버튼이 반응하지 않습니다.

| 빠지는 것 | 증상 | 해결 |
|---|---|---|
| 스크립트 파일 (`%LOCALAPPDATA%\MacroDeckTablet\*.ps1`, `click.wav`) | 일정 "갱신 실패", 클릭음 없음, 썬더버드 종료 무반응 | `install.ps1` 실행 |
| 태블릿 ADB 시리얼 / `adb.exe` 경로 | 밝기·깨우기·끄기 자동화 전부 실패 | `install.ps1` 이 감지해 `macro-deck/build/` 에 채워 줌 |
| 구글 캘린더 비공개 주소 (보안상 저장소에 없음) | 일정이 "갱신 실패" | `scripts/gcal/setup_gcal.ps1` 로 직접 입력 |
| Claude 계정 로그인 (`%LOCALAPPDATA%\ClaudeProfiles\<계정>\`) | 계정 버튼이 로그인 화면으로 열림 | 새 PC에서 각 계정 다시 로그인 |
| 연동 프로그램 (Libre Hardware Monitor, PowerToys, ADB, 메일, 날씨) | 해당 위젯이 0 / 빈 값 | 연동 설치·연결, 메일 비밀번호 등 비밀값은 복구 키로 복원 |
| PC/기기마다 다른 변수 이름 | CPU 타워·태블릿 RAM 그래프가 0 | `variables.md` 참고해 변수 이름 수정 |

```powershell
# 1) 저장소를 받은 폴더에서
powershell -ExecutionPolicy Bypass -File .\install.ps1
# 2) 구글 캘린더 연결
powershell -ExecutionPolicy Bypass -File .\scripts\gcal\setup_gcal.ps1
```

`install.ps1` 은 스크립트를 `%LOCALAPPDATA%\MacroDeckTablet\` 로 복사하고(썬더버드 것은 `C:\ThunderbirdPortable\`),
`adb devices` 로 태블릿 시리얼을 찾아 `macro-deck/build/*.json` 의 `<ADB_SERIAL>` 을 바꿔 줍니다.

## 구글 캘린더 연결

1. 구글 캘린더(웹) → 설정 → 연결할 캘린더 → **캘린더 통합** → **비공개 주소(iCal 형식)** 복사 (공개 주소 아님)
2. `setup_gcal.ps1` 을 실행해 붙여넣기 (입력은 화면에 표시되지 않고, 이 PC의 `gcal_ics_url.txt` 에만 저장됨)
3. 자동화 "구글 캘린더 일정 갱신 (15분마다)" 가 `gcal_agenda` 변수를 갱신하고, 버튼 라벨 `{{ vars.gcal_agenda }}` 가 그것을 보여줌

> ⚠️ 비공개 주소는 비밀번호와 같습니다. `gcal_ics_url.txt` 는 `.gitignore` 에 들어 있습니다. 실수로 노출했다면 구글 캘린더의 같은 화면에서 **재설정**하세요.
> 구글이 내보내는 iCal 은 구글 캘린더 앱보다 반영이 늦을 수 있습니다.

## 설정 JSON 사용법

- `commandFile` / `args`: 원본 설정은 PowerShell 코드를 버튼·자동화 안에 직접 넣었지만, 여기서는 `scripts/` 의 파일로 분리했습니다.
  `commandFile` 은 `%LOCALAPPDATA%\MacroDeckTablet\` 의 파일 이름, `args` 는 넘기는 인자입니다.
  Macro Deck 에서는 실행 명령에 `& ([scriptblock]::Create([IO.File]::ReadAllText("$env:LOCALAPPDATA\MacroDeckTablet\<파일>"))) <args>` 형태로 넣으면 됩니다
  (실행 정책에 영향받지 않음).
- 블록 id / blockType / UI 메타데이터는 읽기 쉽게 제거했습니다. 그대로 import 되지 않습니다.
- 개인 정보는 `<자리표시자>` 로 바꿨습니다.

| 자리표시자 | 의미 |
|---|---|
| `<ADB_SERIAL>` | `adb devices` 의 태블릿 시리얼 |
| `<DEVICE_NAME>`, `<DEVICE_SLUG>`, `<ADB_DEVICE_ID>` | 태블릿 이름 / Companion 변수 속 기기 식별 문자열 / 배터리 위젯의 기기 id |
| `<DECK_DEVICE_ID>`, `<HOME_FOLDER_ID>` | Macro Deck 클라이언트 id / 홈 폴더 id |
| `<IMAP_INSTANCE_ID>`, `<WEATHER_INSTANCE_ID>` | 메일 / 날씨 연동 인스턴스 id |

## 요구 사항

- Windows 10/11, Windows PowerShell 5.1 이상
- Macro Deck + Android 태블릿(Companion 앱), 태블릿 기능은 ADB(USB 디버깅)
- 연동: Libre Hardware Monitor(CPU/네트워크), PowerToys(창 배치), 배터리 정보, 메일(IMAP), 날씨

## 개인정보 / 보안

- 구글 캘린더 주소, Macro Deck 복구 키, 메일 비밀번호는 이 저장소에 **없습니다**. `.gitignore` 로 실수 커밋도 막아 둡니다.
- 스크립트는 `Stop-Process -Force` 로 프로세스를 강제 종료합니다 (Claude 계정 전환, 썬더버드 종료). 저장하지 않은 작업이 사라질 수 있습니다.
- `.ps1` 은 **UTF-8 BOM** 으로 저장되어 있습니다 (Windows PowerShell 5.1 에서 한글이 깨지지 않게). 편집기에서 BOM 을 지우지 마세요.

## 라이선스

[MIT](LICENSE)
