# Macro Deck 버튼 설정

Macro Deck 에서 각 버튼에 넣는 동작과 설정입니다. `<...>` 로 표시한 값은 본인 환경에 맞게 바꾸세요.
(기기 시리얼, PC 사용자 경로 같은 개인 값은 저장소에 올리지 않기 위해 자리표시자로 두었습니다.)

모든 버튼은 시작 시 **클릭음**을 먼저 재생합니다.

## 공통: 클릭음 (명령 실행, PowerShell)

```powershell
(New-Object Media.SoundPlayer (Join-Path $env:LOCALAPPDATA 'MacroDeckTablet\click.wav')).PlaySync()
```

`%LOCALAPPDATA%\MacroDeckTablet\click.wav` 에 원하는 효과음을 두세요. 타임아웃 5초.

파일 없이 쓰려면 Windows 기본 효과음으로 바꿀 수 있습니다(음소거 버튼은 이 방식입니다).

```powershell
(New-Object Media.SoundPlayer (Join-Path $env:WINDIR 'Media\Windows Navigation Start.wav')).PlaySync()
```

## Claude 계정 전환 키

먼저 **Claude Profile Switcher** 로 계정을 추가해 두세요(README 의 "필수 프로그램" 참고). 그다음 `scripts/claude-switch.ps1` 을 `%LOCALAPPDATA%\MacroDeckTablet\` 에 복사한 뒤, 키마다 "명령 실행"(PowerShell, 타임아웃 60초, 창 숨김)에 아래를 넣습니다.

```powershell
& (Join-Path $env:LOCALAPPDATA 'MacroDeckTablet\claude-switch.ps1') -Account 0   # 기본 프로필
& (Join-Path $env:LOCALAPPDATA 'MacroDeckTablet\claude-switch.ps1') -Account 2   # Account 2
& (Join-Path $env:LOCALAPPDATA 'MacroDeckTablet\claude-switch.ps1') -Account 3   # Account 3
& (Join-Path $env:LOCALAPPDATA 'MacroDeckTablet\claude-switch.ps1') -Account 4   # Account 4
```

권장 설정: 1x1 키, 글자 크기 13, 흰색 글자, 라벨은 `이름\nClaude` 형식.
색상은 계정 아바타 색에 맞추면 구분이 쉽습니다.

| 키 | 배경색 |
|---|---|
| 기본 프로필 | `#d97757` |
| Account 2 | `#4a86b0` |
| Account 3 | `#5e9e70` |
| Account 4 | `#9b6bb8` |

## 일정 위젯 (구글 캘린더)

- 위젯: ActionButton, 크기 2x3, 배경 `#f5f5f5`, 글자색 `#1f2937`, 글자 크기 9, 왼쪽 정렬, 라벨 `{{ vars.gcal_agenda }}`
- 자동화: 시간 이벤트 `cron`, 식 `*/15 * * * *` (15분마다)
- 자동화 동작: 명령 실행(PowerShell, 타임아웃 90초, 창 숨김), **출력 변수 `gcal_agenda`**

```powershell
& ([scriptblock]::Create([IO.File]::ReadAllText((Join-Path $env:LOCALAPPDATA 'MacroDeckTablet\gcal_agenda.ps1'))))
```

> 스크립트가 결과를 콘솔에 직접 출력하므로, 출력을 가공하려면 자동화 쪽 후처리가 아니라 `gcal_agenda.ps1` 자체를 수정해야 합니다.

## 태블릿 밝기 (ADB)

변수 `tablet_brightness`(5~100)를 두고, 버튼이 이 값을 바꾼 뒤 ADB 로 실제 밝기를 적용합니다.

| 버튼 | 변수 동작 |
|---|---|
| 밝기 − | `tablet_brightness` 에 `-5` 더하기 |
| 밝기 + | `tablet_brightness` 에 `5` 더하기 |
| 태블릿 밝기 (가운데) | `tablet_brightness` 를 `50` 으로 설정, 라벨 `태블릿 밝기\n{{ vars.tablet_brightness }}%` |

변수 동작 다음에 "명령 실행"(PowerShell, 타임아웃 15초)을 넣습니다.

```powershell
$adb = '<ADB_PATH>\adb.exe'
$b = [math]::Max(5, [math]::Min(100, [int]{{ vars.tablet_brightness }}))
& $adb -s <DEVICE_SERIAL> shell settings put system screen_brightness_mode 0
& $adb -s <DEVICE_SERIAL> shell settings put system screen_brightness ([int][math]::Round($b * 2.55))
```

- `<ADB_PATH>`: platform-tools 폴더 경로
- `<DEVICE_SERIAL>`: `adb devices` 로 확인한 태블릿 시리얼

## 기타 키

| 키 | 동작 |
|---|---|
| 스크린샷 | ADB 스크린샷 액션, 저장 폴더 `<SCREENSHOT_DIR>` |
| 음소거 | 시스템 "음소거 / 음소거 해제" 액션, 상태 표시(해제됨 `#2f855a`, 음소거 `#c53030`) |
| 항상 위 | PowerToys "Always On Top" 액션 |
| 화면 분할 레이아웃 | PowerToys "Apply Layout" 액션, 레이아웃 GUID `<LAYOUT_GUID>` (PowerToys FancyZones 에서 확인) |
| Thunderbird | 짧게: `<THUNDERBIRD_DIR>\ThunderbirdPortable.exe` 열기 / 길게: 종료 배치 파일 실행 |
| 홈으로 | 폴더 변경 액션 (대상 폴더 ID 는 본인 프로필의 값) |
