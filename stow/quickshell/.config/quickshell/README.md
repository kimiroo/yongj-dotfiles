# quickshell — 셸 UI (Quickshell 0.2.1, QML)

GTK 팝업(`stow/shell-popups`)을 옮겨 오는 중. 단계: 1 앱 메뉴 ✔ · 2 팝업 ✔ · 3 런처(spotlight·클립보드) · 4 바 교체(Waybar·swaync·fuzzel 정리).

- 실행: Mango `exec_once=qs -d -n` (설정 파일을 고치면 Quickshell이 알아서 다시 읽음). 로그: `qs log`
- 여는 법: `~/.config/shell-popups/open <이름> [인자]` → `qs ipc call popups toggle <이름> <인자>`
  (Waybar 버튼·Mango 키는 그대로 `open`을 부름. Quickshell이 안 떠 있으면 예전 GTK 팝업으로)
- 한 번에 하나, 같은 걸 다시 부르면 닫힘, 바깥 클릭·Esc로 닫힘. 레이어 namespace `shell-popup`(Mango 애니메이션 끔)

| 이름 | 파일 | 내용 |
|---|---|---|
| app-menu | `popups/AppMenu.qml` | MATE식 컨텍스트 메뉴: 분류에 호버하면 옆에 별도 하위 메뉴(그 줄 높이, 0.12초 지연으로 대각선 이동 허용). 애니메이션 없음. 바로 타이핑 = 앱 검색. ↑↓ →/Enter ←. `open app-menu Network` = 그 하위 메뉴 열고 시작 |
| volume | `popups/Volume.qml` | 출력 볼륨·음소거, 출력 장치(바꾸면 재생 중인 것도 옮김), 앱별 볼륨 — Pipewire |
| bluetooth | `popups/Bluetooth.qml` | 켜기/끄기, 페어링된 기기 연결·해제·배터리, Scan 10초 → Pair(신뢰+연결) — BlueZ |
| network | `popups/Network.qml` | 유선(IP/서브넷, 우클릭 = 실시간 속도), VPN/WireGuard, Wi-Fi(암호 입력 포함) — `scripts/net`(nmcli) |
| media | `popups/Media.qml` | 앨범 아트, 제목·가수·앨범, 탐색 막대, 이전/재생/다음 — MPRIS |
| sysinfo | `popups/SysInfo.qml` | 인자 cpu / gpu / mem — `scripts/sysinfo`, 2초마다 |
| power | `popups/Power.qml` | 잠금·로그아웃·절전·최대 절전·재시작·끄기(가능한 것만, `~/.config/power`). 마우스 전용 |
| caffeine | `popups/Caffeine.qml` | Disabled(끄기, zzz 아이콘: Nerd Font md-sleep)·무기한·프리셋·직접 입력·화면 켜 두기(체크) (`~/.config/caffeine`) |
| screenshot | `popups/Screenshot.qml` | Region/Window/Monitor/All, R W M A (`~/.config/screenshot`) |

구조
- `shell.qml`: IPC + 팝업 창(마우스가 있는 모니터, `mmsg get cursorpos`). 위치: left / right(위 모서리), cursor(마우스 아래 가운데), top(화면 위 가운데)
- `Theme.qml`: 팔레트(`~/.config/theme/colors.css` 값 복사 — 바꾸면 같이)와 글꼴·줄 치수
- `components/`: MenuRow(줄: 호버 = 배경 + 왼쪽 파란 띠, current = 띠만), Heading(제목/소제목 + 오른쪽 버튼), Btn, Slider, Level,
  Field(입력칸, 포커스 중에도 안내 글자 보임), Note, Sep, Run(명령 실행, 암호는 stdin)
- 새 팝업: `popups/X.qml` (`arg`, `corner`, `signal done()`, 선택 `panelWidth`, `ownFrame`(상자를 직접 그림, 앱 메뉴), `maxHeight`) + `shell.qml`의 `popups`에 등록
- 구조(12-07 개편): 팝업이 열려 있는 동안 모니터마다 투명 창 하나(바 아래). 어느 모니터든 빈 곳 클릭 = 닫기.
  팝업을 바꿔도 창은 그대로. 창마다 팝업 칸 2개(`components/PopupSlot.qml`, 이중 버퍼): 새 팝업은 숨은 칸에서
  만들어지고, 다 되면(데이터 `loaded` + 한 프레임 뒤 레이아웃, 최대 1.5초) 옛 팝업과 한 번에 바뀜.
  → 작은 상자, 떴다 사라졌다 다시 뜨는 깜빡임이 구조적으로 안 생김
- 새 팝업을 누르면 기존 팝업은 바로 닫히고, 새 것은 다 만들어진 뒤 뜸
- 닫히면 `scripts/refocus`: 마우스 아래 창(없으면 전에 포커스된 창)에 `mmsg dispatch focusid`. Mango는 포인터가
  움직여야 포커스를 다시 주므로, 바깥 클릭으로 닫은 뒤 그 창에 키 입력이 안 가던 것 해결
- 데이터를 받아 오는 팝업(network·caffeine·power)은 `property bool loaded`를 둠(첫 데이터가 오면 true)
- CPU/GPU/메모리는 틀이 정해져 있어 기다리지 않음: `SysCache.qml`(싱글턴)이 마지막 값을 들고 있다가
  자리 표시로 바로 보여 주고, 새 값이 같은 자리에 덮어씀. 셸 시작 때 한 번 미리 채움(`SysCache.warm()`)
- 속성 이름을 `onXxx`로 짓지 말 것: QML이 시그널 처리기로 읽음

주의(겪은 것)
- `popups/` 파일을 Loader `source`로 읽으면 `qs.*` import를 못 찾음 → `shell.qml`에 Component로 선언
- 호버 순서: 다음 줄 "들어감"이 이전 줄 "나감"보다 먼저 올 수 있음 → 나갈 때는 자기 줄 것만 취소
- Item 기본 속성과 같은 이름 금지: `right`, `enabled`, `data` 등(덮어쓰면 오류나 내용이 통째로 사라짐)
- 앱 목록(`DesktopEntries`)은 처음 쓸 때부터 비동기로 채워짐 → 셸 시작 때 미리 읽음. `categories`는 문자열이 아니라 목록
- 한글 입력: Qt가 Wayland text-input으로 fcitx5에 붙음(`QT_IM_MODULE` 안 씀). 12-07 앱 메뉴 검색칸에서 확인됨
- 아이콘: Qt 아이콘 테마에 없는 이름(전원 항목의 `system-*`는 Adwaita에 `-symbolic`만)은 깨진 격자로 그려짐 → `iconPath(이름, true)`로 확인하고 없으면 빈칸
