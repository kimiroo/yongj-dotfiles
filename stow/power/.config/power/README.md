# power — 잠금·로그아웃·절전·재부팅·종료

한 곳(`power` 스크립트)에서 처리하고, 세 군데에서 부름:
- 바 맨 오른쪽 전원 아이콘 → 팝업(Quickshell `popups/Power.qml`, 마우스 전용). 팝업을 여는 게 "정말?" 단계, 줄 한 번 클릭 = 실행.
- Super+Shift+Esc → 키보드 전원 메뉴(`popups/PowerMenu.qml`): ↑↓ + Enter 또는 글자 L E S H R P.
- 런처(Super+Space): `Lock`, `Log Out`, `Suspend`, `Hibernate`, `Reboot`, `Power Off`
  (키워드 shutdown/restart/sleep 등으로도 검색됨)

## 되는 것만 보이기
로그인 때 Mango가 `power init`을 한 번 실행: logind에 Suspend/Hibernate/Reboot/PowerOff 가능 여부를 물어
`$XDG_RUNTIME_DIR/power-caps`에 저장하고, 되는 동작만 런처 항목
(`~/.local/share/applications/power-*.desktop`, 생성 파일·저장소 밖)을 만들고 안 되는 건 지움.
팝업·전원 메뉴도 같은 결과로 안 되는 줄을 아예 뺌. 설정을 바꿨으면 `~/.config/power/power init` 다시 실행.
- 터미널: `~/.config/power/power lock|logout|suspend|hibernate|reboot|poweroff`

| 동작 | 명령 |
|---|---|
| lock | `~/.config/quickshell/scripts/lock` (Quickshell 잠금 화면, Quickshell이 없으면 gtklock) |
| logout | `mmsg dispatch quit` (Mango 종료) |
| suspend / hibernate | `systemctl suspend` / `hibernate` (swayidle `before-sleep`가 먼저 잠금) |
| reboot / poweroff | `systemctl reboot` / `poweroff` |

## Hibernate
지금은 불가: 스왑이 zram(메모리 안)뿐이라 logind가 `CanHibernate=na` → 팝업·메뉴·런처에서 숨김. 쓰려면 RAM(31G) 이상 디스크 스왑(btrfs 스왑파일) + `resume=` 커널 인자 +
dracut resume 모듈이 필요 → 원하면 따로 진행.
