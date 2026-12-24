# pc-uptime.ps1 - PC 가동시간을 "가동 3시간 12분" / "가동 1일 3시간" 형식으로 출력합니다.
# 윈도우 "빠른 시작"이 켜져 있으면 LastBootUpTime 이 종료 후 재시작해도 이어지므로,
# 시스템 로그의 "운영 체제 시작"(Kernel-General 12) 시각과 비교해 더 늦은 쪽을 기준으로 삼습니다.
# 자동화가 1분마다 실행해 변수 pc_uptime 에 저장하고, 위젯이 그 변수를 보여줍니다.
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$t = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$e = Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-General'; Id = 12 } -MaxEvents 1 -ErrorAction SilentlyContinue
if ($e -and $e.TimeCreated -gt $t) { $t = $e.TimeCreated }
$s = (Get-Date) - $t
if ($s.Days -gt 0) { $r = '가동 ' + $s.Days + '일 ' + $s.Hours + '시간' }
elseif ($s.Hours -gt 0) { $r = '가동 ' + $s.Hours + '시간 ' + $s.Minutes + '분' }
else { $r = '가동 ' + $s.Minutes + '분' }
[Console]::Out.Write($r)
