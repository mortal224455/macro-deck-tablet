# 1) 경로 기준: C:\ThunderbirdPortable 아래에서 실행 중인 프로세스 종료
Get-CimInstance Win32_Process |
    Where-Object { $_.ExecutablePath -like 'C:\ThunderbirdPortable\*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

# 2) 이름 기준: 위에서 놓친 프로세스 종료
Stop-Process -Name thunderbird, ThunderbirdPortable -Force -ErrorAction SilentlyContinue

# 3) 자식 프로세스까지 최종 정리
& taskkill.exe /F /T /IM thunderbird.exe /IM ThunderbirdPortable.exe 2>$null | Out-Null
