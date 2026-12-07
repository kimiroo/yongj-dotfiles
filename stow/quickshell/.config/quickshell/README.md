# quickshell — 셸 UI (Quickshell 0.2.1, QML)

바·팝업·앱 메뉴·런처·클립보드·알림·잠금 화면 전부. 12-07에 Waybar·swaync·fuzzel·GTK 셸 팝업(popupd)·cliphist-paste를
대체했고, 그 모듈들은 저장소에서 지움(git 기록에 있음).

- 실행: systemd 사용자 서비스(아래 "실행"). 설정 파일을 고치면 Quickshell이 알아서 다시 읽음. 로그: `qs log`
- 여는 법: `qs ipc call popups toggle <이름> <인자>` (바 버튼, Mango 키). 닫기 `qs ipc call popups close`
- 키: Super+Space launcher · Super+V clipboard · Super+Shift+N notifications · Super+Shift+Esc power-menu · Super+Shift+S screenshot
- 한 번에 하나, 같은 걸 다시 부르면 닫힘, 바깥 클릭·Esc로 닫힘. 레이어 namespace `shell-popup`(Mango 애니메이션 끔)

| 이름 | 파일 | 내용 |
|---|---|---|
| app-menu | `popups/AppMenu.qml` | MATE식 컨텍스트 메뉴: 분류에 호버하면 옆에 별도 하위 메뉴(그 줄 높이). 호버 즉시 바뀜(지연·"menu aim" 없음 — 둘 다 굼떠서 뺌. 대각선으로 가면 지나가는 분류로 바뀌니 오른쪽 먼저). 열린 분류의 강조는 다른 줄에 호버하는 순간 꺼짐. 애니메이션 없음. 바로 타이핑 = 앱 검색. ↑↓ →/Enter ←. `open app-menu Network` = 그 하위 메뉴 열고 시작 |
| volume | `popups/Volume.qml` | 출력 볼륨·음소거, 출력 장치, 앱별 볼륨 — Pipewire + `scripts/audio`. 출력 목록에 꺼진 프로필의 출력도 모니터 이름으로 나옴(그래픽카드 HDMI/DP 소리는 한 번에 한 출력만 켜짐 → 누르면 카드 프로필 전환 + 재생 중인 것 옮김). 우클릭 = 숨기기("사용 안 함"), "Hidden (n)"에서 다시 보이기. 숨김 목록: `~/.local/state/quickshell/audio-hidden.json`. 앱 아이콘: 스트림 아이콘 → Steam 게임이면 `steam_icon_<SteamAppId>`(프로세스 환경에서, Proton 포함) → .desktop → 실행 파일 이름 |
| bluetooth | `popups/Bluetooth.qml` + `BtAgent.qml` | 켜기/끄기, **Discoverable**(다른 기기가 찾고 페어링 가능 — 팝업을 닫으면 자동으로 꺼짐), 페어링된 기기 클릭 = 연결·끊기(페어링은 그대로)·배터리, 우클릭 = Connect/Disconnect·Forget(페어링 해제), Scan 10초 → Pair(끝나면 신뢰+연결) — BlueZ. 페어링은 **에이전트** `scripts/bt-agent`가 받음(없으면 BlueZ가 "No agent available"로 거절, GNOME은 자체 에이전트가 있었음): 기기가 PIN·숫자 입력, 숫자 비교(같은지 확인), 페어링 허락을 물으면 Wi-Fi 비밀번호처럼 줄 아래에 입력칸·Reject/Pair가 펼쳐짐 — 여기서 시작한 페어링은 그 기기 줄 아래, 다른 기기가 걸어온 페어링은 Discoverable 줄 아래(Discoverable이 꺼져 있으면 바로 거절. Pairable은 늘 켬: BlueZ에선 Pairable = bondable이라 꺼 두면 페어링 키를 저장 안 해서 끊는 순간 페어링이 풀림, 12-08 마우스). 질문이 왔는데 팝업이 닫혀 있으면 열림, 닫으면 거절. 60초 안에 답 없으면 거절. 에이전트 ↔ Quickshell: `qs ipc call bt request|cancel`, 답은 `bt-agent reply <id> yes|no [값]`(세션 버스). 사용자 서비스 `systemd/bt-agent.service`(로그인 때 시작, 한 번 `systemctl --user enable --now ~/.config/quickshell/systemd/bt-agent.service`). 로그 `journalctl --user -u bt-agent` |
| battery | `popups/Battery.qml` + `BatteryInfo.qml` | 노트북만(배터리 없으면 바에 안 보임). 잔량·상태·남은 시간·소비 전력·수명(있으면), 전원 프로필 Power saver / Balanced / Performance(현재 = 띠) — Quickshell UPower·PowerProfiles(Fedora는 tuned-ppd가 같은 D-Bus API, 암호 없이 바뀜) |
| network | `popups/Network.qml` | 유선(IP/서브넷, 우클릭 = 실시간 속도), VPN/WireGuard(클릭 = 연결/끊기, 우클릭 = Connect/Disconnect·Auto-connect), Wi-Fi — `scripts/net`(nmcli). Wi-Fi 우클릭 = 연결/끊기·잊기·자동 연결 켜고 끄기, 새로 연결할 때 "Auto" 선택. 한 목록: 연결됨 "Connected, nn%"(파란 띠)·저장됨 "Saved, nn%"(자동 연결인데 지금 안 붙음)·"Manual, nn%"(자동 연결 꺼짐 — 왜 안 붙었는지)·나머지 순(모두 흰 글씨). 끊기는 저장은 그대로(NetworkManager가 다시 연결할 때까지 자동 재연결 안 함) |
| media | `popups/Media.qml` | 앨범 아트, 제목·가수·앨범, 탐색 막대, 이전/재생/다음 — MPRIS |
| sysinfo | `popups/SysInfo.qml` | 인자 cpu / gpu / mem — `scripts/sysinfo`(JSON), 2초마다. 세 팝업 같은 틀·고정 너비: 이름 붙은 막대(CPU Overall / GPU 3D·VRAM·Memory bus·CUDA·Encode·Decode·PCIe — 카드·드라이버가 안 알려 주는 값은 막대째 빠짐 / 메모리 RAM·Swap), 숫자 칸 3개(CPU 온도·최고 클럭·부하 평균 / GPU 온도·전력·팬 / 메모리 사용 %·Available·캐시), CPU는 스레드별 작은 막대(아래 번호 00~11 = Linux cpu0~, 자릿수 맞춤, 스레드가 많으면 번호를 건너뛰며 표시), GPU는 클럭·PCIe 한 줄. GPU 값은 `scripts/gpu.py`(바 % 도 같이 씀): NVIDIA는 드라이버의 NVML 라이브러리를 직접 부름(ctypes, nvidia-smi 실행 없음; CUDA = 연산 전용 프로세스의 사용률, 3D = 나머지), AMD는 amdgpu sysfs + DRM fdinfo(Compute·Copy·Encode·Decode), Intel은 DRM fdinfo(3D·Compute·Copy·Video) — AMD·Intel은 실제 카드로 시험 못 함. NVIDIA "Copy"(복사 엔진) 사용률은 NVML에 없어 PCIe 전송량(막대 = 지금 링크 대역 대비)으로 대신, PCIe는 쉴 때 낮은 세대로 내려가서 "(now 1.0)" 표시, 아래 상위 5개 앱(같은 이름 프로세스는 합침, `×n`). 탭: Overview / Processes(전체 목록, 스크롤). GPU 앱은 기본 `[3D]`(3D/연산 %, 3D 막대와 같은 값, `nvidia-smi pmon`) 순, 앱 목록(또는 `[3D]`)을 클릭하면 `[VRAM]` 순으로 전환. CPU 앱 %는 전체 CPU 기준(0.5초 측정) |
| power | `popups/Power.qml` | 잠금·로그아웃·절전·최대 절전·재시작·끄기(가능한 것만, `~/.config/power`). 마우스 전용 |
| caffeine | `popups/Caffeine.qml` | Disabled(끄기, 달 아이콘)·무기한·프리셋·직접 입력·화면 켜 두기(체크) (`~/.config/caffeine`) |
| (screenshot) | `Freeze.qml` (팝업 아님) | Super+Shift+S: 누른 순간 화면을 멈춘 덮개 + Region/Window/Monitor/All, R W M A (`~/.config/screenshot`의 `freeze`가 `qs ipc call shot freeze`로 엶) |
| launcher | `popups/Launcher.qml` | Super+Space(fuzzel 대체). 화면 가운데 위쪽 상자, 입력 = 앱 찾기(이름 정확 → 시작 → 단어 시작 → 포함 → 설명·키워드 → 글자 순서 "ffx"), 자주 실행한 앱이 위(`~/.local/state/quickshell/launcher.json`). `f ` 또는 `` ` ``로 시작 = 파일(12-07 `'` → `` ` ``)(fuzzel-spotlight 색인, `spotlight --search-typed`, 열 때 홈 색인 갱신), Enter 열기·Ctrl+Enter 폴더 열기. **계산기**(12-07): 수식(`12*3.5`, `(1+2)^3`, `sqrt(2)`, `=pi*2`)이면 결과가 첫 줄, Enter·클릭 = 결과 복사(+ - * / % ^ 괄호, sqrt·pi·e, eval 없이 자체 파서). ↑↓·Ctrl+J/K·Tab·PgUp/PgDn. Quickshell이 없으면 Super+Space는 예전 fuzzel |
| display | `popups/Display.qml` + `scripts/display` | 바의 모니터 아이콘(트윙클 트레이처럼). 모니터마다 밝기 슬라이더(DDC/CI, ddcutil; 드래그 중 0.12초마다 전송. 노트북 내장 화면 "Built-in"은 백라이트 `/sys/class/backlight`를 systemd-logind `SetBrightness`로 — sudo·brightnessctl 없이, 최소 1%. 밝기 키 = `display step ±5`, Mango)와 끄기/켜기(wlopm), "Turn off displays" = 전부 끄고 마우스·키보드 입력 시 다시 켜짐(swayidle; 켜진 마지막 모니터를 끄면 같은 방식). 바 아이콘 위 스크롤 = 전체 밝기 ±5. DDC/CI가 없는 모니터는 슬라이더 대신 안내. 모니터→I2C 버스 대응은 `$XDG_RUNTIME_DIR/display-ddc.json`에 캐시. 바 아이콘은 모니터 |
| clipboard | `popups/Clipboard.qml` + `scripts/clip` | Super+V(cliphist-paste 대체). 가운데 상자, cliphist 기록 최신순, 입력 = 거르기. Enter·클릭 = 원래 창에 바로 붙여넣기(터미널은 Ctrl+Shift+V, `wtype`), Shift+Enter = 복사만, Del·우클릭 = 지우기, Clear = 기록 전부(고정은 남음). 이미지는 "Image 크기" 줄. **고정(pin)**: Ctrl+P 또는 줄 오른쪽 압정 → 맨 위에 늘 표시, 내용 사본을 `~/.local/share/quickshell/clip-pins/`에 따로 보관(기록 비우기·cliphist 개수 제한과 무관). 드롭다운 터미널(Super+`, `baseline.dropdown`)도 터미널로 침 |
| notifications | `popups/Notifications.qml` | 알림 센터(swaync 대체): 바 종 아이콘 / Super+Shift+N. 최신순 카드(앱 아이콘·이름·시간, 제목, 본문 4줄, 그림, 버튼), 클릭 = 앱의 기본 동작, x = 지우기. 위에 Do not disturb·Clear all |
| (OSD) | `Osd.qml` (팝업 아님) | 볼륨·밝기 OSD(12-08): 포커스된 모니터 아래 가운데, 아이콘·막대·%, 마지막 변경 1.5초 뒤 사라짐, 클릭 통과. 볼륨 = 기본 출력의 볼륨·음소거가 바뀔 때마다(키·wpctl·앱 어디서든; 볼륨 팝업이 열려 있거나 기본 출력이 바뀐 직후엔 안 뜸), 밝기 = `qs ipc call osd brightness <0-100>`(`scripts/display step`, 밝기 키). Mango 레이어 `osd` 애니메이션 끔 |
| power actions | `PowerActions.qml` | 전원 동작 목록 하나(이름·아이콘·되는 것만, `power-caps`): 바 전원 팝업·전원 메뉴·런처·앱 메뉴 `Power`가 같이 씀 |
| power-menu | `popups/PowerMenu.qml` | Super+Shift+Esc 키보드 전원 메뉴. 바 바로 아래 가운데(12-07, 캡처 선택창처럼), 선택은 Lock부터. ↑↓/JK/Tab + Enter·Space, 또는 글자 L E S H R P 바로. 바 버튼의 power 팝업(마우스 전용)과 같은 동작 |

구조
- `shell.qml`: IPC + 팝업 창(마우스가 있는 모니터, `mmsg get cursorpos`). 위치: left / right(위 모서리), cursor(마우스 아래 가운데), top(화면 위 가운데), spot(가운데 조금 위: 런처·클립보드·전원 메뉴)
- `Theme.qml`: 팔레트(`~/.config/theme/colors.css` 값 복사 — 바꾸면 같이)와 글꼴·줄 치수. 팝업·메뉴·토스트는 불투명(12-07: 반투명 + Mango 실시간 흐림이 호버마다 깜박이고 글씨가 안 보였음). 반투명은 상단바만(`barGlass` 0.4, 뒤는 `components/BarBackdrop.qml`이 바탕화면을 직접 흐림). 글씨는 colors.css보다 밝게(fg `#f2f4f8`, muted `#b4bac6`)
- `components/`: MenuRow(줄: 호버 = 배경 + 왼쪽 파란 띠, current = 띠만, 선택: 오른쪽 작은 버튼 `actionGlyph`), Heading(제목/소제목 + 오른쪽 버튼), ActionRow(줄 아래 펼치는 버튼·입력 줄: 높이 `Theme.ctlH` 26 + 위아래 `Theme.actPad` 5로 통일, 안의 Btn/Field는 `Layout.fillHeight`), Btn, Slider, Level,
  Field(입력칸, 포커스 중에도 안내 글자 보임), Note, Sep, Run(명령 실행, 암호는 stdin)
- 새 팝업: `popups/X.qml` (`arg`, `corner`, `signal done()`, 선택 `panelWidth`, `ownFrame`(상자를 직접 그림, 앱 메뉴), `maxHeight`) + `shell.qml`의 `popups`에 등록
- 구조(12-07 개편): 팝업이 열려 있는 동안 모니터마다 투명 창 하나(바 아래). 어느 모니터든 빈 곳 클릭 = 닫기.
  팝업을 바꿔도 창은 그대로. 창마다 팝업 칸 2개(`components/PopupSlot.qml`, 이중 버퍼): 새 팝업은 숨은 칸에서
  만들어지고, 다 되면(데이터 `loaded` + 한 프레임 뒤 레이아웃, 최대 1.5초) 옛 팝업과 한 번에 바뀜.
  → 작은 상자, 떴다 사라졌다 다시 뜨는 깜빡임이 구조적으로 안 생김
- 새 팝업을 누르면 기존 팝업은 바로 닫히고, 새 것은 다 만들어진 뒤 뜸
- 닫히면 `scripts/refocus`가 창 하나에 `mmsg dispatch focusid`(Mango는 포인터가 움직여야 포커스를 다시 줌):
  바깥 클릭으로 닫으면 마우스 아래 창, 그 밖(Esc, 팝업 안에서 고름)은 **팝업을 열 때 포커스였던 창**(shell.qml이 열 때
  `mmsg get focusing-client`로 기억). 클립보드 붙여넣기가 마우스 아래의 엉뚱한 창으로 가던 것 해결
- 키 입력: 팝업이 다 만들어지면 Loader(포커스 범위)에 포커스 → 팝업 안의 `focus: true` 항목(검색 칸)이 키를 받음.
  전에는 팝업 자체에 포커스를 줘서 런처·앱 메뉴·클립보드 검색 칸을 한 번 눌러야 입력됐음
- 데이터를 받아 오는 팝업(network·caffeine·power)은 `property bool loaded`를 둠(첫 데이터가 오면 true)
- CPU/GPU/메모리는 틀이 정해져 있어 기다리지 않음: `SysCache.qml`(싱글턴)이 마지막 값을 들고 있다가
  자리 표시로 바로 보여 주고, 새 값이 같은 자리에 덮어씀. 셸 시작 때 한 번 미리 채움(`SysCache.warm()`)
- PAM 설정을 자기 폴더(`configDirectory`)에 두면 `include login`도 그 폴더에서 찾아 실패 → 모든 비밀번호가 틀렸다고 나옴(12-07). `/etc/pam.d`의 것을 씀
- 속성 이름을 `onXxx`로 짓지 말 것: QML이 시그널 처리기로 읽음

주의(겪은 것)
- `popups/` 파일을 Loader `source`로 읽으면 `qs.*` import를 못 찾음 → `shell.qml`에 Component로 선언
- Pipewire: 앱 재생 스트림은 `isStream && isSink`(싱크로 들어가는 쪽). `media.class`는 추적 전엔 `properties`에 없음
- 호버 순서: 다음 줄 "들어감"이 이전 줄 "나감"보다 먼저 올 수 있음 → 나갈 때는 자기 줄일 때만 지움
- Item 기본 속성과 같은 이름 금지: `right`, `enabled`, `data` 등(덮어쓰면 오류나 내용이 통째로 사라짐)
- 앱 아이콘: 셸 시작 때 모든 앱 아이콘을 백그라운드로 한 번 불러 두고 계속 참조(`shell.qml`, 숨은 Repeater) → Qt 이미지 캐시에 늘 있음. 처음 여는 분류가 아이콘 읽느라 가끔 굼뜨던 것. MenuRow 아이콘도 비동기. 캐시는 URL+크기로 맞추므로 MenuRow와 같은 `iconPath(이름, true)`·18px
- 앱 목록(`DesktopEntries`)은 처음 쓸 때부터 비동기로 채워짐 → 셸 시작 때 미리 읽음. `categories`는 문자열이 아니라 목록
- 한글 입력: Qt가 Wayland text-input으로 fcitx5에 붙음(`QT_IM_MODULE` 안 씀). 12-07 앱 메뉴 검색칸에서 확인됨
- 아이콘: Qt 아이콘 테마에 없는 이름(전원 항목의 `system-*`는 Adwaita에 `-symbolic`만)은 깨진 격자로 그려짐 → `iconPath(이름, true)`로 확인하고 없으면 빈칸

## 잠금 화면 (12-07, gtklock 대체)

| 파일 | 하는 일 |
|---|---|
| `lock/Lock.qml` | ext-session-lock(모든 모니터를 덮음) + PAM(`/etc/pam.d/login`, 글자 로그인과 같은 비밀번호 확인). 로그인 화면과 같은 모양: 처음엔 배경화면 + 시계(모든 모니터), 클릭/키 = 어두워지며 비밀번호 칸(첫 글자도 들어감), Esc·30초 = 처음으로. 비밀번호 칸은 마우스 포인터가 있는 모니터에만(잠글 때는 `mmsg get cursorpos`의 모니터), 옮겨도 입력한 글자는 그대로(`typed` 하나를 같이 씀). 키보드 포커스가 다른 모니터에 있어도 입력·Backspace·Enter·Esc 됨 |
| `scripts/lock` | `qs ipc call lock lock` 후 화면이 다 덮일 때까지(`isLocked`, 최대 3초) 기다림. Quickshell이 응답 없으면 서비스 재시작 후 다시(~5초), 그래도 안 되면 실패(저널 `-t lock`). 다른 잠금 프로그램 없음 |

- 부르는 곳: Super+Esc, swayidle(10분, 절전 직전), `power lock`
- 잠겨 있는 동안 `$XDG_RUNTIME_DIR/quickshell-locked` 있음 → Quickshell이 죽어도(Mango는 화면을 계속 가림)
  systemd가 다시 띄우고 다시 잠금. 헤드리스 Mango에서 확인함(잠금 → 강제 종료 → 다시 실행 → 다시 잠김)
- 잠금 화면 비상(화면이 멈춤·비밀번호 칸이 안 뜸 등): Ctrl+Alt+F3 → 로그인 → `systemctl --user restart quickshell`
  → 원래 화면(Ctrl+Alt+F1/F2)에 새 잠금 화면. 비밀번호 자체가 안 먹으면(PAM 고장) `loginctl terminate-user $USER`
  (세션 종료, 열린 창 잃음). 비상용 gtklock은 12-07 지움(설정은 git 기록 `e6b5a6e:stow/gtklock`)

## 바 (12-07, Waybar 대체)

| 파일 | 하는 일 |
|---|---|
| `Bar.qml` | 모니터마다 하나(위쪽, top 레이어, 높이 30). 배치·모양은 Waybar 그대로. 클릭 → 팝업(`openPopup` → `shell.qml`의 toggle) |
| `Mango.qml` | 싱글턴. `mmsg watch all-monitors` 한 줄씩 → 모니터별 태그·레이아웃·포커스 창. `onMonitor(이름, dispatch...)` = 그 모니터로 `focusmon` 후 실행 |
| `BarData.qml` | 싱글턴. `scripts/barstat`(CPU·메모리·GPU·네트워크, 2초마다 JSON 한 줄), 카페인(30초 + `qs ipc call bar refresh`), GTK 다크(`gsettings monitor`) |
| `Notifs.qml` | 싱글턴, 알림 서버(`org.freedesktop.Notifications`, swaync 대체). 모든 알림을 센터용으로 보관, 새 알림은 토스트. 방해 금지(`~/.local/state/quickshell/dnd`, 위급은 그래도 뜸). 포커스된 창이 전체 화면(게임·영상, 가짜 전체 화면 제외)이면 자동으로 방해 금지처럼 조용(`Mango.fullscreen`, 위급만 뜸, 알림은 센터에 남음). 일시 알림(transient)은 토스트만. `qs ipc call notifications toggleDnd / clear / count`. 소리: 토스트마다 `canberra-gtk-play`, 모든 앱 같은 소리(앱이 요청한 sound-name/sound-file은 무시): 보통 = `sounds/normal.oga`(테마의 message-new-instant "댕" + 잔향을 +6 dB), 위급 = `sounds/critical.oga`(짧은 "삐 삐", 테마의 dialog-warning은 너무 작았음). 조용히 있다 오는 첫 소리 앞부분이 잘리던 것은 소리 장치가 잠들어서 → `stow/wireplumber`. 방해 금지로 토스트가 안 뜰 때, 앱이 suppress-sound를 줄 때(자기 소리를 냄), `quietApps`에 넣은 앱은 소리 없음 |
| `Toasts.qml` | 토스트: 포커스된 모니터 오른쪽 위(바 아래), 밝은 배경 + 테두리(`Theme.toastBg`·`borderHi`), 다 배치된 뒤(글 줄바꿈·그림, 약 0.1초) 한 번에 보임, 최대 5개, 6초(앱이 정한 시간이 있으면 그것, 위급은 닫을 때까지), 마우스를 올리면 멈춤. 클릭 = 기본 동작, x = 지우기. 시간이 지나 사라진 건 센터에 남음. 레이어 `notifications` |
| `components/NotifCard.qml` | 토스트·센터 공용 알림 카드 |
| `Icons.qml` + `components/PathIcon.qml` | 픽셀 격자 바 아이콘(GPU, 램, 유선, 블루투스): 1단위 = 1px SVG 경로, 바 색을 따름 |
| `popups/TrayMenu.qml` | 트레이 아이콘 우클릭 메뉴(DBusMenu)를 우리 메뉴 모양으로. 하위 메뉴는 옆 상자. arg = 트레이 항목 id |

- 태그: 1~4는 늘, 5 이상은 창이 있거나 지금 보고 있을 때만. 클릭 = 보기, 우클릭 = 함께 보기
- 트레이: 좌클릭 = 앱 동작(메뉴만 있는 앱은 메뉴), 우클릭 = 메뉴, 가운데 = 보조 동작, 휠 = 스크롤.
  Waybar를 끄면 트레이 감시자(StatusNotifierWatcher)를 Quickshell이 맡음: 바꾼 뒤 `qs`를 다시 시작해야 함.
  wine-sni-bridge는 감시자가 바뀌면 아이콘을 다시 등록함
- Wine/Proton 트레이 아이콘(id `wine-tray-…`)은 D-Bus 메뉴가 없음 → 우클릭은 `scripts/tray context <id>`가
  ContextMenu를 보내 앱이 자기 메뉴를 띄움. Wine은 메뉴를 아이콘의 X11 위치(= 다리 프로그램의 숨은 창)에 띄우므로,
  먼저 그 창을 마우스 밑으로 옮김(`mmsg dispatch movewin`) — 안 그러면 왼쪽 위 구석이나 모니터 밖에 뜸.
  주의: `movewin`은 "-N"/"+N"을 상대 이동으로 읽음(음수 좌표를 바로 못 줌) → 지금 위치와의 차이로 옮김.
  다리 창 크기는 Mango 규칙에서 `width:32,height:32`(1은 100%로 읽혀 화면만 한 창이 됐었음)
- 카페인 스크립트는 바뀔 때 `qs ipc call bar refresh`를 보냄(Waybar 신호도 남아 있지만 무해)
- 알림 종: 숫자 = 센터에 있는 알림 수(파란색), 빗금 종 = 방해 금지. 클릭 = 센터, 우클릭 = 방해 금지 켜기/끄기
- 아이콘: 라이트/다크 = 해/달, 디스플레이 = 모니터, 나머지는 Font Awesome. **GPU·램·유선·블루투스는 픽셀 격자로 그림**
  (`Icons.qml` + `components/PathIcon.qml`, 12-07): SVG 경로인데 1단위 = 1픽셀, 모든 경계가 정수 좌표 → 1배에서 또렷
  (정수 배율 2·3배도). 전에는 640×512 좌표로 그려 14px로 줄여서 경계가 픽셀 사이에 떨어져 뭉개졌음(Phosphor도 같은
  이유로 흐렸음). 둥근 모서리는 반투명 픽셀(`soft`). 각 아이콘 위 주석의 픽셀 그림이 원본.
  바 칸 너비를 정수로 올림하고(`Math.ceil`) 아이콘 위치도 반올림 → 아이콘이 0.5px 자리에 놓여 흐려지지 않음
- 한/EN: Fcitx 트레이 항목 대신 글자 배지(Fcitx 아이콘 이름이 한글일 때 `fcitx-hangul` → "한", 아니면 "EN", 색은 늘 같음). 클릭 = 전환.
  Fcitx 원래 아이콘(`input-keyboard-symbolic`)은 Qt 아이콘 테마에 없어 깨진 격자로 나왔음
- 툴팁: 항목(트레이 아이콘 포함)에 0.5초 올리면 아래에 작은 상자, 떼거나 클릭하면 사라짐(`Seg`의 `tip`, 바마다 하나의 `PopupWindow`).
  **상태만** 보여 줌(마우스 동작 안내는 아래 표). 시계 = ISO 날짜 + 영어 요일(`2026-12-07 Mon 13:51`), 볼륨 = 출력 장치 이름 +
  `Volume: nn%`, 네트워크 = 종류·장치, 링크 속도(유선은 협상 속도, Wi-Fi는 현재 속도; `scripts/barstat`의 `speed`), IP, 속도,
  디스플레이 = 모니터별 밝기, 알림 = `n new notifications` + `Do not disturb: on/off/on (fullscreen)`, 트레이 = 앱이 주는 툴팁.
  디스플레이 밝기는 **폴링하지 않음**: 버튼에 마우스가 올라오는 순간 한 번 읽음(`scripts/display list`, DDC/CI라 약 0.4초 →
  툴팁 지연 0.5초 안에 끝남), 휠로 바꾼 뒤 0.7초 후 한 번 더. DDC/CI는 느리고 자주 물으면 모니터가 버벅이거나 명령을 놓치는 일이 있음

마우스 동작 (툴팁에는 안 씀)

| 항목 | 클릭 | 우클릭 | 가운데 | 휠 |
|---|---|---|---|---|
| `/user` | 앱 메뉴 | | | |
| 태그 | 보기 | 함께 보기 | | |
| 레이아웃 | 다음 레이아웃 | | | |
| 음악 | 미디어 팝업 | 재생/일시정지 | 다음 곡 | |
| 트레이 | 앱 동작 | 메뉴 | 보조 동작 | 스크롤 |
| 한/EN | 전환 | | | |
| 카페인(머그컵) | 패널 | 켜기/끄기 | | |
| 해/달 | 라이트 ↔ 다크 | | | |
| 디스플레이(모니터) | 밝기·끄기 팝업 | | | 모든 모니터 밝기 ±5 |
| 블루투스 | 팝업 | 켜기/끄기 | | |
| CPU·GPU·메모리 | 시스템 정보 팝업 | | | |

CPU·GPU·메모리·네트워크는 **아이콘만**(12-08: 숫자가 많아 바가 복잡했고 네트워크 속도는 매초 바뀌어 꿈틀거림). 값은 툴팁과 팝업에. 숫자는 볼륨·배터리·시계만.

| 네트워크 | 팝업 | IP 표시 켜기/끄기 | | |
| 볼륨 | 팝업 | 음소거 | | ±1% |
| 배터리(노트북만, 없으면 숨김) | 배터리·전원 프로필 팝업 | 다음 전원 프로필 | | |
| 시계 | 시간 ↔ 날짜 | | | |
| 알림 종 | 알림 센터 | 방해 금지 켜기/끄기 | | |
| 전원 | 전원 팝업 | | | |

## 실행 (12-07부터 systemd 사용자 서비스)

- `systemd/quickshell.service` (`ExecStart=qs -n`, `Restart=on-failure`): 죽으면 2초 뒤 다시 뜸.
  12-07 Quickshell 0.2.1이 자기 IPC 서버(`IpcServerConnection::onReadyRead`)에서 한 번 SIGSEGV로 죽어 바가 사라졌음
- 새 설치 시 한 번: `systemctl --user link ~/.config/quickshell/systemd/quickshell.service`
- Mango: `exec_once=systemctl --user start quickshell`. 다시 시작: `systemctl --user restart quickshell`
  (`qs kill` 뒤 바로 `qs -d -n`을 하면 옛 것이 아직 살아 있어서 `-n`이 새 것을 그냥 끝내 버림 — 그래서 바가 사라졌었음)
- 성공한 다시 읽기 뒤의 "Config reloaded" 알림은 끔(`Quickshell.inhibitReloadPopup()`), 실패하면 그대로 뜸
- 로그: `qs log` 또는 `journalctl --user -u quickshell`

## 소리 파일

- `sounds/normal.oga`: freedesktop 소리 테마(sound-theme-freedesktop, CC-BY-SA 3.0 등)의 message-new-instant를 +6 dB:
  `ffmpeg -i /usr/share/sounds/freedesktop/stereo/message-new-instant.oga -af volume=6dB -c:a libvorbis -q:a 6 sounds/normal.oga`
- `sounds/critical.oga`: 2 kHz + 6 kHz 배음 0.07초 × 2, 사이 0.05초. 리미터로 눌러 꽉 채움(평균 −4 dB, 최대 0 dB —
  파일로 낼 수 있는 최대; 더 크게는 시스템 볼륨):

```
ffmpeg -f lavfi -i "sine=frequency=2000:duration=0.07" -f lavfi -i "sine=frequency=6000:duration=0.07" \
  -f lavfi -i "anullsrc=r=44100:cl=mono" \
  -filter_complex "[0][1]amix=inputs=2:weights=1 0.33:normalize=0,volume=21dB,alimiter=limit=0.97:attack=1:release=5:level=disabled,afade=t=in:d=0.005,afade=t=out:st=0.065:d=0.005,aresample=44100[b];[2]atrim=duration=0.05[s];[b]asplit[b1][b2];[b1][s][b2]concat=n=3:v=0:a=1" \
  -c:a libvorbis sounds/critical.oga
```
