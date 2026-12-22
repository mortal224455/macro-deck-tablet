<#
  wake-tablet.ps1
  Macro Deck 시작 직후에는 ADB 가 아직 준비되지 않아 ADB wake 액션이 실패할 수 있습니다.
  태블릿이 연결될 때까지 최대 90초 기다린 뒤 화면을 켜고, adb reverse(tcp:8193)를 설정하고,
  Macro Deck Companion 앱을 띄웁니다. 자동화의 타임아웃은 120초로 두세요.
  예)  wake-tablet.ps1 -Serial <ADB_SERIAL>
#>
param(
  [Parameter(Mandatory = $true)][string]$Serial,
  [string]$Adb = (Join-Path $env:APPDATA 'MacroDeck\platform-tools\platform-tools\adb.exe')
)
$end = (Get-Date).AddSeconds(90)
while ((& $Adb -s $Serial get-state 2>$null) -ne 'device') {
  if ((Get-Date) -ge $end) { exit 1 }
  Start-Sleep -Seconds 3
}
& $Adb -s $Serial shell input keyevent 224 | Out-Null
& $Adb -s $Serial reverse tcp:8193 tcp:8193 | Out-Null
& $Adb -s $Serial shell am start -n app.macrodeck.companion/.MainActivity 2>&1 | Out-Null
exit $LASTEXITCODE
