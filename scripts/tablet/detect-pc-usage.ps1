<#
  detect-pc-usage.ps1
  PC 의 마지막 입력(키보드/마우스) 이후 경과 시간을 보고 태블릿 상태 명령을 stdout 으로 출력합니다.
    전원 미연결 -> unplugged  (dumpsys battery 의 powered 항목이 모두 false. 이때는 깨우지 않습니다)
    35초 미만   -> wake-0 / wake-1  (30초 단위로 번갈아 출력 = 같은 값이 반복되지 않게 해서 변수 변경 이벤트가 매번 발생)
    600초 이상  -> idle
    그 사이      -> wait
  wake 일 때는 ADB 로 밝기 설정, 화면 깨우기(키 이벤트), Macro Deck Companion 앱이 앞에 없으면 다시 실행합니다.
  또 adb reverse(tcp:8193)가 없으면 만들어 줍니다 (태블릿 -> PC Macro Deck 서버 연결용).

  자동화는 이 출력을 변수 pc_tablet_cmd 에 저장하고, 값(wake-0/wake-1/idle/unplugged)에 따라 ADB wake/sleep 을 실행합니다.
  예)  detect-pc-usage.ps1 -Serial <ADB_SERIAL> -Brightness 50
#>
param(
  [Parameter(Mandatory = $true)][string]$Serial,
  [int]$Brightness = 50,
  [string]$Adb = (Join-Path $env:APPDATA 'MacroDeck\platform-tools\platform-tools\adb.exe')
)
Add-Type -Namespace W -Name I -MemberDefinition '[StructLayout(LayoutKind.Sequential)]public struct L{public uint s;public uint t;}[DllImport("user32.dll")]public static extern bool GetLastInputInfo(ref L p);'
$p = New-Object 'W.I+L'
$p.s = 8
[void][W.I]::GetLastInputInfo([ref]$p)
$n = [int64][Environment]::TickCount -band 4294967295
$d = (($n - $p.t) -band 4294967295) / 1000
$unplugged = $false
if (Test-Path $Adb) {
  $r = & $Adb -s $Serial reverse --list 2>$null
  if (-not ($r -match '8193')) { & $Adb -s $Serial reverse tcp:8193 tcp:8193 | Out-Null }
  $bat = (& $Adb -s $Serial shell dumpsys battery 2>$null) -join ' '
  $unplugged = ($bat -match 'powered: false') -and ($bat -notmatch 'powered: true')
}
if ($unplugged) { $o = 'unplugged' }
elseif ($d -lt 35) {
  $o = 'wake-' + ([int][math]::Floor([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() / 30) % 2)
  if (Test-Path $Adb) {
    $b = [math]::Max(5, [math]::Min(100, $Brightness))
    & $Adb -s $Serial shell settings put system screen_brightness_mode 0 | Out-Null
    & $Adb -s $Serial shell settings put system screen_brightness ([int][math]::Round($b * 2.55)) | Out-Null
    & $Adb -s $Serial shell input keyevent 59 | Out-Null
    $f = & $Adb -s $Serial shell dumpsys window 2>$null | Select-String 'mCurrentFocus' | Select-Object -First 1
    if ($f -and ($f -notmatch 'app.macrodeck.companion')) { & $Adb -s $Serial shell am start -n app.macrodeck.companion/.MainActivity | Out-Null }
  }
}
elseif ($d -ge 600) { $o = 'idle' }
else { $o = 'wait' }
[Console]::Out.Write($o)
