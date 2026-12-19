param([string]$TestFile = '', [int]$Days = 5, [int]$MaxLines = 24)
# 구글 캘린더 비공개 ICS 주소 -> 앞으로 N일 일정 텍스트 (Macro Deck 변수 gcal_agenda 용)
# 비공개 ICS 주소는 %LOCALAPPDATA%\MacroDeckTablet\gcal_ics_url.txt 에 한 줄로 저장 (저장소에 올리지 말 것)
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:LOCALAPPDATA 'MacroDeckTablet'
$cache = Join-Path $dir 'gcal_agenda_cache.txt'
$urlFile = Join-Path $dir 'gcal_ics_url.txt'
$nl = [string][char]10
$map = @{ SU = 0; MO = 1; TU = 2; WE = 3; TH = 4; FR = 5; SA = 6 }

function ParseDt([string]$line) {
  $idx = $line.IndexOf(':')
  $head = $line.Substring(0, $idx)
  $val = $line.Substring($idx + 1).Trim()
  if (($head -match 'VALUE=DATE(?!-)') -or ($val.Length -eq 8)) {
    return @{ Dt = [datetime]::ParseExact($val.Substring(0, 8), 'yyyyMMdd', $null); AllDay = $true }
  }
  $utc = $val.EndsWith('Z')
  $dt = [datetime]::ParseExact($val.TrimEnd('Z'), 'yyyyMMdd\THHmmss', $null)
  if ($utc) { $dt = [datetime]::SpecifyKind($dt, 'Utc').ToLocalTime() }
  elseif ($head -match 'TZID=([^;:]+)') {
    $tz = $Matches[1]
    if ($tz -ne 'Asia/Seoul') { try { $dt = [TimeZoneInfo]::ConvertTime($dt, [TimeZoneInfo]::FindSystemTimeZoneById($tz), [TimeZoneInfo]::Local) } catch { } }
  }
  return @{ Dt = $dt; AllDay = $false }
}

function ExpandRule($ev, $s, $winStart, $winEnd) {
  if (-not $ev.R) { return ,@($s.Dt) }
  $r = @{}
  foreach ($p in ($ev.R -split ';')) { $kv = $p -split '=', 2; if ($kv.Count -eq 2) { $r[$kv[0]] = $kv[1] } }
  $freq = $r['FREQ']
  $int = 1; if ($r['INTERVAL']) { $int = [int]$r['INTERVAL'] }
  $count = 0; if ($r['COUNT']) { $count = [int]$r['COUNT'] }
  $until = $null
  if ($r['UNTIL']) { $u = $r['UNTIL']; if ($u.Length -ge 8) { $until = [datetime]::ParseExact($u.Substring(0, 8), 'yyyyMMdd', $null) } }
  $byRaw = @(); if ($r['BYDAY']) { $byRaw = @($r['BYDAY'] -split ',') }
  $dows = @()
  foreach ($b in $byRaw) { $k = $b -replace '^[+-]?\d+', ''; if ($map.ContainsKey($k)) { $dows += $map[$k] } }
  $bmd = @(); if ($r['BYMONTHDAY']) { $bmd = @($r['BYMONTHDAY'] -split ',' | ForEach-Object { [int]$_ }) }
  $startDate = $s.Dt.Date
  $tod = $s.Dt.TimeOfDay
  if ($freq -eq 'WEEKLY' -and $dows.Count -eq 0) { $dows = @([int]$startDate.DayOfWeek) }
  $limit = $winEnd
  if ($until -and $until.AddDays(1) -lt $limit) { $limit = $until.AddDays(1) }
  $d = $startDate
  if ($count -eq 0 -and $winStart.AddDays(-1) -gt $d) { $d = $winStart.AddDays(-1) }
  $res = @()
  $n = 0
  while ($d -lt $limit) {
    $match = $false
    if ($freq -eq 'DAILY') { $match = ((($d - $startDate).Days % $int) -eq 0) }
    elseif ($freq -eq 'WEEKLY') {
      $wk = [math]::Floor((($d.AddDays(-[int]$d.DayOfWeek)) - ($startDate.AddDays(-[int]$startDate.DayOfWeek))).Days / 7)
      $match = ((($wk % $int) -eq 0) -and ($dows -contains [int]$d.DayOfWeek))
    }
    elseif ($freq -eq 'MONTHLY') {
      $mm = ($d.Year * 12 + $d.Month) - ($startDate.Year * 12 + $startDate.Month)
      if (($mm % $int) -eq 0) {
        if ($bmd.Count -gt 0) { $match = ($bmd -contains $d.Day) }
        elseif ($byRaw.Count -gt 0) {
          foreach ($b in $byRaw) {
            $k = $b -replace '^[+-]?\d+', ''
            $ord = $b -replace '[A-Z]', ''
            if ($map.ContainsKey($k) -and ([int]$d.DayOfWeek -eq $map[$k])) {
              if ($ord -eq '') { $match = $true }
              elseif ([int]$ord -gt 0) { if ([math]::Ceiling($d.Day / 7) -eq [int]$ord) { $match = $true } }
              elseif ($d.AddDays(7).Month -ne $d.Month) { $match = $true }
            }
          }
        }
        else { $match = ($d.Day -eq $startDate.Day) }
      }
    }
    elseif ($freq -eq 'YEARLY') {
      $match = ((($d.Year - $startDate.Year) % $int) -eq 0) -and ($d.Month -eq $startDate.Month) -and ($d.Day -eq $startDate.Day)
    }
    if ($match) {
      $n++
      if ($count -gt 0 -and $n -gt $count) { break }
      $res += ($d + $tod)
    }
    $d = $d.AddDays(1)
  }
  return ,$res
}

try {
  if ($TestFile) { $raw = [IO.File]::ReadAllText($TestFile, [Text.Encoding]::UTF8) }
  else {
    $url = ([IO.File]::ReadAllText($urlFile)).Trim()
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $wc = New-Object Net.WebClient
    $wc.Encoding = [Text.Encoding]::UTF8
    $raw = $wc.DownloadString($url)
  }
  $raw = [regex]::Replace($raw, '\r?\n[ \t]', '')
  $lines = [regex]::Split($raw, '\r?\n')
  $events = New-Object System.Collections.ArrayList
  $cur = $null
  foreach ($l in $lines) {
    if ($l -eq 'BEGIN:VEVENT') { $cur = @{ EX = @() }; continue }
    if ($l -eq 'END:VEVENT') { if ($null -ne $cur) { [void]$events.Add($cur) }; $cur = $null; continue }
    if ($null -eq $cur) { continue }
    if ($l.StartsWith('DTSTART')) { $cur.S = $l }
    elseif ($l.StartsWith('DTEND')) { $cur.E = $l }
    elseif ($l.StartsWith('SUMMARY')) { $cur.T = $l.Substring($l.IndexOf(':') + 1) }
    elseif ($l.StartsWith('RRULE:')) { $cur.R = $l.Substring(6) }
    elseif ($l.StartsWith('EXDATE')) { $cur.EX += $l }
    elseif ($l.StartsWith('RECURRENCE-ID')) { $cur.RID = $l }
    elseif ($l.StartsWith('UID:')) { $cur.U = $l.Substring(4) }
    elseif ($l -eq 'STATUS:CANCELLED') { $cur.X = $true }
  }
  $now = Get-Date
  $today = $now.Date
  $winEnd = $today.AddDays($Days)
  $skip = @{}
  foreach ($ev in $events) {
    if ($ev.RID -and $ev.U) { try { $skip[($ev.U + '|' + (ParseDt $ev.RID).Dt.ToString('yyyyMMdd'))] = $true } catch { } }
  }
  $occ = New-Object System.Collections.ArrayList
  foreach ($ev in $events) {
    try {
      if ($ev.X -or -not $ev.S) { continue }
      $s = ParseDt $ev.S
      $e = $null; if ($ev.E) { $e = ParseDt $ev.E }
      $title = [string]$ev.T
      $title = $title.Replace('\n', ' ').Replace('\,', ',').Replace('\;', ';').Replace('\\', '\').Trim()
      if ($title -eq '') { $title = '(제목 없음)' }
      $exd = @{}
      foreach ($x in $ev.EX) { foreach ($v in ($x.Substring($x.IndexOf(':') + 1) -split ',')) { if ($v.Length -ge 8) { $exd[$v.Substring(0, 8)] = $true } } }
      $starts = ExpandRule $ev $s $today $winEnd
      foreach ($st in $starts) {
        $key = $st.ToString('yyyyMMdd')
        if ($exd.ContainsKey($key)) { continue }
        if ($ev.R -and $ev.U -and $skip.ContainsKey($ev.U + '|' + $key)) { continue }
        if ($s.AllDay) {
          $dur = 1; if ($e) { $dur = [math]::Max(1, ($e.Dt.Date - $s.Dt.Date).Days) }
          for ($k = 0; $k -lt $dur; $k++) {
            $day = $st.Date.AddDays($k)
            if ($day -ge $today -and $day -lt $winEnd) { [void]$occ.Add([pscustomobject]@{ Day = $day; Sort = $day; Label = '종일'; Title = $title }) }
          }
        }
        else {
          $len = [TimeSpan]::FromHours(1); if ($e) { $len = $e.Dt - $s.Dt }
          if ($st -ge $today -and $st -lt $winEnd -and ($st + $len) -ge $now) {
            [void]$occ.Add([pscustomobject]@{ Day = $st.Date; Sort = $st; Label = $st.ToString('HH:mm'); Title = $title })
          }
        }
      }
    } catch { }
  }
  $names = @('일', '월', '화', '수', '목', '금', '토')
  $out = New-Object System.Collections.ArrayList
  for ($i = 0; $i -lt $Days; $i++) {
    $d = $today.AddDays($i)
    # 날짜 구분선: 빈 줄 없이 "----- 12/18(금) -----" 형태로 칸 절약
    [void]$out.Add(('----- {0}/{1}({2}) -----' -f $d.Month, $d.Day, $names[[int]$d.DayOfWeek]))
    $items = @($occ | Where-Object { $_.Day -eq $d } | Sort-Object Sort, Title)
    if ($items.Count -eq 0) { [void]$out.Add('  일정 없음') }
    foreach ($it in $items) {
      $t = $it.Title; if ($t.Length -gt 12) { $t = $t.Substring(0, 11).TrimEnd() + '…' }
      [void]$out.Add(('  {0} {1}' -f $it.Label, $t))
    }
  }
  if ($out.Count -gt $MaxLines) { $out = @($out[0..($MaxLines - 2)]) + '…' }
  $text = ($out -join $nl)
  if (-not $TestFile) { [IO.File]::WriteAllText($cache, $text, (New-Object Text.UTF8Encoding($false))) }
  [Console]::Out.Write($text)
}
catch {
  try { [IO.File]::WriteAllText((Join-Path $dir 'gcal_agenda_error.txt'), $_.Exception.Message) } catch { }
  $msg = '일정 갱신 실패'
  if ((-not $TestFile) -and (Test-Path $cache)) { $msg = ([IO.File]::ReadAllText($cache, [Text.Encoding]::UTF8)) + $nl + '(갱신 실패)' }
  [Console]::Out.Write($msg)
}
