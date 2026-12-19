param([int]$Account = 0)
# Claude 데스크톱 앱 계정 전환 토글 (Windows)
#   -Account 0 (기본) : 기본 프로필 <-> 다른 계정 프로필 전환
#   -Account N        : %LOCALAPPDATA%\ClaudeProfiles\Account N 프로필 토글
#       - 해당 계정이 실행 중이면 종료
#       - 아니면 다른 Claude 를 모두 종료하고 해당 계정으로 실행한 뒤 창을 앞으로 가져옴
# 전제(Account N 용): Claude Profile Switcher (MIT) 로 계정을 추가해 둘 것
#   - %LOCALAPPDATA%\ClaudeProfiles\Account N 프로필 폴더
#   - %LOCALAPPDATA%\ClaudeProfiles\settings.json 의 InstallCache.Exe (Claude 실행 파일 경로)
#   배포처로 보이는 저장소: https://github.com/Piwqust/claude-switcher/releases

function Front([bool]$wantAcc, [string]$pat) {
  Add-Type -TypeDefinition 'using System;using System.Runtime.InteropServices;public static class FW{[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]public static extern bool ShowWindowAsync(IntPtr h,int c);[DllImport("user32.dll")]public static extern bool IsIconic(IntPtr h);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);}' -ErrorAction SilentlyContinue
  for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Milliseconds 500
    $ps = Get-CimInstance Win32_Process -Filter "Name='Claude.exe'" | Where-Object { ($_.CommandLine -like $pat) -eq $wantAcc }
    foreach ($p in $ps) {
      $g = Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue
      if ($g -and $g.MainWindowHandle -ne 0) {
        $h = $g.MainWindowHandle
        if ([FW]::IsIconic($h)) { [void][FW]::ShowWindowAsync($h, 9) }
        [FW]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [FW]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)  # Alt 키로 포커스 제한 우회
        [void][FW]::SetForegroundWindow($h)
        return
      }
    }
  }
}

$ErrorActionPreference = 'SilentlyContinue'
$all = Get-CimInstance Win32_Process -Filter "Name='Claude.exe'"

if ($Account -gt 0) {
  $pat = "*ClaudeProfiles\Account $Account*"
  $acc = @($all | Where-Object { $_.CommandLine -like $pat })
  $def = @($all | Where-Object { $_.CommandLine -notlike $pat })
  if ($acc.Count -gt 0) {
    foreach ($p in $acc) { Stop-Process -Id $p.ProcessId -Force }
  } else {
    foreach ($p in $def) { Stop-Process -Id $p.ProcessId -Force }
    $cfg = Get-Content "$env:LOCALAPPDATA\ClaudeProfiles\settings.json" -Raw | ConvertFrom-Json
    $exe = $cfg.InstallCache.Exe
    $arg = '--user-data-dir="' + "$env:LOCALAPPDATA\ClaudeProfiles\Account $Account" + '"'
    Start-Sleep -Milliseconds 800
    Start-Process -FilePath $exe -ArgumentList $arg
    Front $true $pat
  }
}
else {
  # 기본 프로필: 어떤 Account 프로필도 아닌 Claude 프로세스
  $pat = '*ClaudeProfiles\Account *'
  $acc = @($all | Where-Object { $_.CommandLine -like $pat })
  $def = @($all | Where-Object { $_.CommandLine -notlike $pat })
  if ($def.Count -gt 0) {
    foreach ($p in $def) { Stop-Process -Id $p.ProcessId -Force }
  } else {
    foreach ($p in $acc) { Stop-Process -Id $p.ProcessId -Force }
    Start-Sleep -Milliseconds 800
    # Microsoft Store(MSIX) 설치본 실행. 설치 방식이 다르면 이 줄을 수정
    Start-Process 'shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude'
    Front $false $pat
  }
}
