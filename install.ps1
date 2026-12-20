<#
  install.ps1 - 새 PC 설치 도우미 (Windows PowerShell 5.1 이상)

  Macro Deck 백업(설정)에는 아래 것들이 들어 있지 않아서 새 PC에서 버튼이 동작하지 않습니다.
    - 설정이 불러다 쓰는 스크립트 파일        -> 이 스크립트가 복사해 줍니다
    - 태블릿(ADB) 시리얼 / adb.exe 경로         -> 이 스크립트가 감지해서 JSON 에 채워 줍니다 (macro-deck\build\)
    - 구글 캘린더 비공개 주소                     -> scripts\gcal\setup_gcal.ps1 로 직접 입력
    - Claude 계정 로그인, 연동 프로그램           -> README 의 체크리스트 참고

  사용법
    powershell -ExecutionPolicy Bypass -File .\install.ps1
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -AdbSerial ABC123 -Adb 'D:\tools\adb.exe'
#>
param(
  [string]$AdbSerial = '',
  [string]$Adb = (Join-Path $env:APPDATA 'MacroDeck\platform-tools\platform-tools\adb.exe')
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:LOCALAPPDATA 'MacroDeckTablet'
New-Item -ItemType Directory -Force $dest | Out-Null

Write-Host "[1/4] 스크립트 복사 -> $dest" -ForegroundColor Cyan
$files = Get-ChildItem (Join-Path $repo 'scripts') -Recurse -Filter *.ps1 | Where-Object { $_.Directory.Name -ne 'thunderbird' }
foreach ($f in $files) { Copy-Item $f.FullName (Join-Path $dest $f.Name) -Force; Write-Host "   $($f.Name)" }
$tb = 'C:\ThunderbirdPortable'
if (Test-Path $tb) {
  Copy-Item (Join-Path $repo 'scripts\thunderbird\*') $tb -Force
  Write-Host '   ThunderbirdPortable 종료 스크립트 복사'
}
else { Write-Host '   (C:\ThunderbirdPortable 없음 - 썬더버드 종료 버튼은 건너뜁니다)' }

Write-Host '[2/4] 클릭음 확인' -ForegroundColor Cyan
$wav = Join-Path $dest 'click.wav'
if (-not (Test-Path $wav)) { Write-Host "   click.wav 가 없습니다. 버튼 클릭음을 쓰려면 짧은 wav 파일을 여기에 넣으세요: $wav" -ForegroundColor Yellow }

Write-Host '[3/4] 태블릿(ADB) 확인' -ForegroundColor Cyan
if (-not (Test-Path $Adb)) {
  Write-Host "   adb.exe 를 찾지 못했습니다: $Adb  (-Adb 로 경로를 지정하세요)" -ForegroundColor Yellow
}
elseif (-not $AdbSerial) {
  $devs = @(& $Adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "`tdevice$" } | ForEach-Object { ($_ -split "`t")[0] })
  if ($devs.Count -eq 1) { $AdbSerial = $devs[0]; Write-Host "   감지된 기기: $AdbSerial" }
  elseif ($devs.Count -gt 1) { $devs | ForEach-Object { Write-Host "    - $_" }; $AdbSerial = Read-Host '   사용할 시리얼 입력' }
  else { Write-Host '   연결된 기기가 없습니다 (USB 디버깅/승인 확인). 나중에 -AdbSerial 로 다시 실행하세요.' -ForegroundColor Yellow }
}

Write-Host '[4/4] 설정 JSON 자리표시자 치환 -> macro-deck\build' -ForegroundColor Cyan
$build = Join-Path $repo 'macro-deck\build'
New-Item -ItemType Directory -Force $build | Out-Null
foreach ($j in Get-ChildItem (Join-Path $repo 'macro-deck') -Filter *.json) {
  $t = [IO.File]::ReadAllText($j.FullName, [Text.Encoding]::UTF8)
  if ($AdbSerial) { $t = $t.Replace('<ADB_SERIAL>', $AdbSerial) }
  [IO.File]::WriteAllText((Join-Path $build $j.Name), $t, (New-Object Text.UTF8Encoding($false)))
  Write-Host "   $($j.Name)"
}

Write-Host ''
Write-Host '남은 작업' -ForegroundColor Green
Write-Host '  1) 구글 캘린더 연결:  powershell -ExecutionPolicy Bypass -File scripts\gcal\setup_gcal.ps1'
Write-Host '  2) Claude 계정 버튼:  각 계정을 새 PC에서 다시 로그인 (README 참고)'
Write-Host '  3) Macro Deck 연동(ADB, 날씨, 메일, PowerToys, Libre Hardware Monitor 등) 설치/연결 후 macro-deck\build 의 JSON 을 참고해 위젯/자동화 구성'
if (-not $AdbSerial) { Write-Host '  4) 태블릿 기능을 쓰려면 ADB 기기를 연결하고 install.ps1 을 다시 실행' -ForegroundColor Yellow }
