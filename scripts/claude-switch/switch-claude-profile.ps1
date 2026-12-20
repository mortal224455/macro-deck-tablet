<#
  switch-claude-profile.ps1
  Claude Desktop 계정(프로필) 전환 토글.

  동작
    - 대상 계정이 실행 중이면 그 계정만 종료합니다.
    - 실행 중이 아니면 Claude 를 전부 종료한 뒤 대상 계정을 실행하고, 창을 앞으로 가져옵니다.

  사용법
    switch-claude-profile.ps1                     # 기본 계정 (Microsoft Store 설치본, 프로필 폴더 없음)
    switch-claude-profile.ps1 -Profile 'Account 3'  # %LOCALAPPDATA%\ClaudeProfiles\Account 3 프로필

  프로필 계정은 `Claude.exe --user-data-dir="<프로필 폴더>"` 로 실행합니다.
  Claude.exe 경로는 %LOCALAPPDATA%\ClaudeProfiles\settings.json 의 InstallCache.Exe 를 먼저 보고,
  없으면 설치된 Claude 패키지(Get-AppxPackage)에서 찾습니다.
  (각 프로필의 로그인 정보는 그 폴더 안에 있으므로 다른 PC로 옮겨지지 않습니다. 새 PC에서 다시 로그인하세요.)
#>
param([string]$Profile = '')

$ErrorActionPreference = 'SilentlyContinue'
$root = Join-Path $env:LOCALAPPDATA 'ClaudeProfiles'
$aumid = 'shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude'
$isProfile = [bool]$Profile
$pat = if ($isProfile) { '*ClaudeProfiles\' + $Profile + '*' } else { '*ClaudeProfiles\*' }

function Front([bool]$wantMatch) {
  Add-Type -TypeDefinition 'using System;using System.Runtime.InteropServices;public static class FW{[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]public static extern bool ShowWindowAsync(IntPtr h,int c);[DllImport("user32.dll")]public static extern bool IsIconic(IntPtr h);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);}' -ErrorAction SilentlyContinue
  for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Milliseconds 500
    $ps = Get-CimInstance Win32_Process -Filter "Name='Claude.exe'" | Where-Object { ($_.CommandLine -like $pat) -eq $wantMatch }
    foreach ($p in $ps) {
      $g = Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue
      if ($g -and $g.MainWindowHandle -ne 0) {
        $h = $g.MainWindowHandle
        if ([FW]::IsIconic($h)) { [void][FW]::ShowWindowAsync($h, 9) }
        [FW]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [FW]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
        [void][FW]::SetForegroundWindow($h)
        return
      }
    }
  }
}

$all = Get-CimInstance Win32_Process -Filter "Name='Claude.exe'"
$running = @($all | Where-Object { ($_.CommandLine -like $pat) -eq $isProfile })
if ($running.Count -gt 0) {
  foreach ($p in $running) { Stop-Process -Id $p.ProcessId -Force }
  return
}
foreach ($p in $all) { Stop-Process -Id $p.ProcessId -Force }
Start-Sleep -Milliseconds 800
if ($isProfile) {
  $exe = $null
  $cfgPath = Join-Path $root 'settings.json'
  if (Test-Path $cfgPath) { $exe = (Get-Content $cfgPath -Raw | ConvertFrom-Json).InstallCache.Exe }
  if (-not $exe) { $exe = Join-Path (Get-AppxPackage -Name Claude).InstallLocation 'app\Claude.exe' }
  $arg = '--user-data-dir="' + (Join-Path $root $Profile) + '"'
  Start-Process -FilePath $exe -ArgumentList $arg
}
else {
  Start-Process $aumid
}
Front $isProfile
