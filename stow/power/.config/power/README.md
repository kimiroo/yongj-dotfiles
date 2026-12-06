# power — 잠금·로그아웃·절전·재부팅·종료

한 곳(`power` 스크립트)에서 처리하고, 세 군데에서 부름:
- Waybar 맨 오른쪽 전원 아이콘 → 팝업(`~/.config/shell-popups/power`). 팝업을 여는 게 "정말?" 단계, 줄 한 번 클릭 = 실행.
- fuzzel(Super+Space 등): `Lock`, `Log Out`, `Suspend`, `Hibernate`, `Reboot`, `Power Off`
  (`~/.local/share/applications/power-*.desktop`, 키워드 shutdown/restart/sleep 등으로도 검색됨)
- 터미널: `~/.config/power/power lock|logout|suspend|hibernate|reboot|poweroff`

| 동작 | 명령 |
|---|---|
| lock | `gtklock -d` |
| logout | `mmsg dispatch quit` (Mango 종료) |
| suspend / hibernate | `systemctl suspend` / `hibernate` (swayidle `before-sleep`가 먼저 잠금) |
| reboot / poweroff | `systemctl reboot` / `poweroff` |

## Hibernate
지금은 불가: 스왑이 zram(메모리 안)뿐이라 logind가 `CanHibernate=na`. 팝업에선 흐리게 표시,
fuzzel에서 고르면 알림만 뜸. 쓰려면 RAM(31G) 이상 디스크 스왑(btrfs 스왑파일) + `resume=` 커널 인자 +
dracut resume 모듈이 필요 → 원하면 따로 진행.
