# mem-top5.ps1 - 프로세스 이름별 메모리(WorkingSet) 합계 상위 5개를 "순위 이름 용량G" 형식으로 출력합니다.
# 자동화가 15초마다 실행해 변수 mem_top5 에 저장하고, 버튼 라벨이 그 변수를 보여줍니다.
$r = Get-Process | Group-Object Name | ForEach-Object { [pscustomobject]@{ n = $_.Name; m = ($_.Group | Measure-Object WorkingSet64 -Sum).Sum } } | Sort-Object m -Descending | Select-Object -First 5
$i = 0
$l = foreach ($x in $r) {
  $i++
  $nm = $x.n; if ($nm.Length -gt 8) { $nm = $nm.Substring(0, 8) }
  "$i $nm " + ('{0:N1}G' -f ($x.m / 1GB))
}
[Console]::Out.Write([string]::Join([string][char]10, $l))
