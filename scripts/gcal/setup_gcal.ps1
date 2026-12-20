# setup_gcal.ps1 - 구글 캘린더 비공개 iCal 주소를 이 PC에만 저장합니다 (입력값은 화면에 표시되지 않음).
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
$dir = Join-Path $env:LOCALAPPDATA 'MacroDeckTablet'
New-Item -ItemType Directory -Force $dir | Out-Null
Write-Host ''
Write-Host '=== 구글 캘린더 일정 연결 ===' -ForegroundColor Cyan
Write-Host ''
Write-Host '1) 웹 브라우저에서 구글 캘린더 > 설정(톱니바퀴) > 설정'
Write-Host '2) 왼쪽 내 캘린더 목록에서 연결할 캘린더 선택 > 캘린더 통합'
Write-Host '3) 비공개 주소(iCal 형식) 오른쪽 복사 아이콘 클릭 (공개 주소 아님!)'
Write-Host '4) 아래에 붙여넣고 Enter (입력한 글자는 화면에 보이지 않습니다)'
Write-Host ''
Write-Host '※ 이 주소는 비밀번호와 같습니다. 다른 사람에게 공유하지 마세요.' -ForegroundColor Yellow
Write-Host ''
$sec = Read-Host '비공개 iCal 주소' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
$url = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
$url = $url.Trim()
if (-not ($url -like 'https://calendar.google.com/calendar/ical/*.ics')) {
  Write-Host '주소 형식이 올바르지 않습니다. 비공개 주소(iCal 형식)를 다시 복사해 주세요.' -ForegroundColor Red
  Read-Host 'Enter를 누르면 닫힙니다'
  exit
}
[IO.File]::WriteAllText((Join-Path $dir 'gcal_ics_url.txt'), $url, (New-Object Text.UTF8Encoding($false)))
Write-Host '저장 완료. 일정을 불러오는 중...' -ForegroundColor Green
$res = & ([scriptblock]::Create([IO.File]::ReadAllText((Join-Path $dir 'gcal_agenda.ps1')))) | Out-String
Write-Host ''
Write-Host '--- 불러온 결과 ---' -ForegroundColor Cyan
Write-Host $res
Read-Host 'Enter를 누르면 닫힙니다'
