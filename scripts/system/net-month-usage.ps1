<#
  net-month-usage.ps1
  물리 네트워크 어댑터의 송수신 바이트 증가분을 1분마다 누적해서 '이번 달 사용량'을 계산합니다.
  상태는 %LOCALAPPDATA%\macrodeck_net_month.json 에 저장되고, 달이 바뀌면 0으로 초기화됩니다.

  -Direction up    : 상태 파일을 갱신하고 이번 달 업로드량("12.34 GB")을 출력
  -Direction down  : 상태 파일에서 이번 달 다운로드량을 읽어 출력
  (자동화가 up 을 먼저 실행하고 이어서 down 을 실행합니다)
#>
param([ValidateSet('up', 'down')][string]$Direction = 'up')
$f = Join-Path $env:LOCALAPPDATA 'macrodeck_net_month.json'
if ($Direction -eq 'up') {
  $m = Get-Date -Format yyyy-MM
  $s = $null
  if (Test-Path $f) { $s = Get-Content $f -Raw | ConvertFrom-Json }
  if (-not $s) { $s = [pscustomobject]@{ m = $m; tx = 0; rx = 0; a = [pscustomobject]@{} } }
  if ($s.m -ne $m) { $s.m = $m; $s.tx = 0; $s.rx = 0 }
  foreach ($n in Get-NetAdapter -Physical) {
    $t = Get-NetAdapterStatistics -Name $n.Name -ErrorAction SilentlyContinue
    if (-not $t) { continue }
    if ($t.SentBytes -le 0 -and $t.ReceivedBytes -le 0) { continue }
    $k = $n.Name; $p = $s.a.$k
    if ($p) {
      $u = $t.SentBytes - $p.tx; if ($u -lt 0 -or $u -gt 3e9) { $u = 0 }
      $d = $t.ReceivedBytes - $p.rx; if ($d -lt 0 -or $d -gt 3e9) { $d = 0 }
      $s.tx += $u; $s.rx += $d
    }
    $s.a | Add-Member -Force -NotePropertyName $k -NotePropertyValue ([pscustomobject]@{ tx = $t.SentBytes; rx = $t.ReceivedBytes })
  }
  $s | ConvertTo-Json -Compress -Depth 4 | Set-Content $f
  [Console]::Out.Write('{0:N2} GB' -f ($s.tx / 1GB))
}
else {
  $s = Get-Content $f -Raw | ConvertFrom-Json
  [Console]::Out.Write('{0:N2} GB' -f ($s.rx / 1GB))
}
