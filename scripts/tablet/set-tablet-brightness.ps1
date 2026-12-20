<#
  set-tablet-brightness.ps1
  ADB 로 안드로이드 태블릿의 화면 밝기를 % 값으로 설정합니다 (자동 밝기 끔, 최소 5% ~ 최대 100%).

  예)  set-tablet-brightness.ps1 -Serial <ADB_SERIAL> -Percent 50
  시리얼은 `adb devices` 로 확인합니다.
#>
param(
  [Parameter(Mandatory = $true)][string]$Serial,
  [int]$Percent = 50,
  [string]$Adb = (Join-Path $env:APPDATA 'MacroDeck\platform-tools\platform-tools\adb.exe')
)
$b = [math]::Max(5, [math]::Min(100, $Percent))
& $Adb -s $Serial shell settings put system screen_brightness_mode 0
& $Adb -s $Serial shell settings put system screen_brightness ([int][math]::Round($b * 2.55))
