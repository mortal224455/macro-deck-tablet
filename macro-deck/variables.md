# 사용자 변수 목록

Macro Deck 에서 **직접 만들어 두어야** 하는 변수입니다 (자동화의 `outputVariable` / `set-variable` 이 값을 채웁니다).
타입은 표의 값을 따르세요. 처음 값은 비워두거나 0 이면 됩니다.

| 변수 | 타입 | 값을 채우는 곳 | 쓰는 곳 |
|---|---|---|---|
| `gcal_agenda` | text | 자동화 "구글 캘린더 일정 갱신 (15분마다)" | 위젯 `gcal-agenda` |
| `mem_top5` | text | 자동화 "메모리 사용 TOP5 (15초마다)" | 위젯 `mem-top5` |
| `pc_uptime` | text | 자동화 "PC 가동시간 (1분마다)" | 위젯 "PC 가동시간" |
| `net_speed_down_mb` / `net_speed_up_mb` | numeric | 자동화 "다운로드/업로드 속도 MB 변환" | 위젯 `download-graph` / `upload-graph` |
| `net_month_down` / `net_month_up` | text | 자동화 "이번 달 인터넷 사용량" | 위의 그래프 부제목 |
| `tablet_brightness` | numeric | 자동화 "배터리에 따른 태블릿 밝기", 밝기 ± 버튼 | 태블릿 폴더 버튼, `set-tablet-brightness.ps1` |
| `pc_tablet_cmd` | text | 자동화 "PC 사용 감지 (30초마다)" | 자동화 "PC 사용 중 태블릿 켜짐 유지" |
| `cpu_p_avg` / `cpu_e_avg` | numeric | 자동화 "CPU P/E 코어 평균·활성" | CPU 타워 위젯, 타워 자동화 |
| `cpu_p_active` / `cpu_e_active` | text | 자동화 "CPU P/E 코어 평균·활성" | CPU 타워 위젯 |
| `cpu_p_tower` / `cpu_e_tower` | text | 자동화 "CPU P/E 타워" | CPU 타워 위젯 |

## 연동(Integration)이 만들어 주는 변수 (직접 만들 필요 없음, 연동을 설치/연결해야 생김)

| 연동 | 변수 예 |
|---|---|
| Libre Hardware Monitor | `cpu_total_load`, `cpu_core__N_thread__M_load`, `cpu_core__N_load`, `download_speed_throughput`, `upload_speed_throughput` |
| System | `system_volume_percent`, `system_ram_used_gb`, `system_disk_0_read_bytes_per_second`, `system_disk_0_write_bytes_per_second` |
| ADB | `adb_device_battery_level` |
| Companion | `companion_<기기>_memory_used_percent` |

> CPU 코어 변수 이름은 CPU 에 따라 다릅니다 (이 저장소는 i7-14700: P코어 8개=16스레드, E코어 12개 기준).
> 다른 CPU 면 `automations.json` 의 "CPU P/E 코어 평균·활성" 에서 변수 이름과 나누는 수(16.0 / 12.0)를 바꾸세요.
