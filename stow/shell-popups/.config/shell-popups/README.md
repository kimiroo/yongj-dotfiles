> 2026-12-07부터 Quickshell(`stow/quickshell`)로 옮김. 이 GTK 팝업은 Quickshell이 안 떠 있을 때만 쓰는 예비(바 교체 후 삭제 예정).

# shell-popups

Waybar에서 클릭하면 뜨는 작은 패널들. Python + GTK3 + gtk-layer-shell(새 패키지 없음).

| 실행 파일 | 바에서 | 내용 |
|---|---|---|
| `app-menu` | `/사용자` (맨 왼쪽) | 앱 메뉴. 왼쪽 분류(▶)에 마우스를 올리면 오른쪽에 앱 목록, 클릭하면 실행 |
| `sysinfo cpu` | CPU 수치 | 스레드별 부하·클럭, 온도(Tctl·Tccd: Ryzen은 코어별 온도 없음), load average |
| `sysinfo gpu` | GPU 수치 | NVIDIA(nvidia-smi): 사용률, VRAM, 온도, 전력, 팬, 클럭, VRAM 쓰는 프로세스 |
| `sysinfo mem` | 메모리 수치 | 사용/가용/캐시, 스왑, 메모리 많이 쓰는 프로세스 |
| `volume` | 볼륨 (우클릭 = 음소거) | 출력 볼륨·음소거, 출력 장치 바꾸기, 앱별 볼륨 (pactl) |
| `media` | Now playing (우클릭 = 재생/일시정지, 가운데 = 다음) | 앨범 아트, 제목·아티스트·앨범, 이전/재생·일시정지/다음, 탐색 막대(끌어서 이동). playerctl(MPRIS). 웹 앨범 아트는 `~/.cache/media-popup/`에 한 번 받아 둠 |
| `network` | 네트워크 아이콘 | 유선: 우클릭하면 IP/서브넷 ↔ 실시간 ↓/↑ 전송 속도 전환(실수로 끊기지 않게 연결/끊기 없음). VPN: NetworkManager의 VPN·WireGuard 연결이 있으면 표시, 누르면 연결/끊기(추가는 `nmcli connection import type wireguard file wg0.conf` 등). Wi-Fi: 켜기/끄기, 다시 찾기, 신호 %, 연결·저장된 것은 Wi-Fi 아래·나머지는 Other networks, 누르면 연결/끊기, 암호가 필요하면 패널 안에서 입력(암호는 nmcli 표준 입력으로 저장, 명령줄에 안 남음). 802.1X는 nmcli로 |
| `bluetooth` | 블루투스 아이콘 (우클릭 = 켜기/끄기) | 켜기/끄기, 등록된 기기(누르면 연결/끊기, 배터리), 새 기기 찾기(10초) → 누르면 등록·신뢰·연결 (bluetoothctl). PIN/암호 입력이 필요한 기기(일부 키보드)는 터미널의 `bluetoothctl`로 |

- 위치: 앱 메뉴는 왼쪽 위, 나머지는 **누른 아이콘 바로 밑**(마우스 위치 기준, `mmsg get cursorpos`), 누른 모니터에 뜸.
- **빠르게 뜨게**: 바는 `open <팝업> [인자]`를 실행 → 상주 데몬 `popupd`에 FIFO로 요청(GTK가 이미 떠 있어 약 0.1초).
  데몬이 없으면 `open`이 데몬을 띄우고 이번 한 번은 팝업을 직접 실행(약 0.25초). 데몬이 죽어도 다음 클릭에 다시 뜸.
  팝업 모듈은 `create(인자) -> (패널, 위치, CSS)`를 내놓고, 단독으로도 실행 가능(`./sysinfo cpu`).
- 공통(`popup.py`): 팔레트 `~/.config/theme/colors.css`, 직각. 화면 전체에 투명한 판을 깔고 그 위에
  패널을 띄움 → **바깥 클릭, Esc, 같은 버튼 다시 누르기**로 닫힘. 다른 팝업을 열면 이전 것은 닫힘.
- sysinfo는 2초마다 갱신. Mango에서 애니메이션 끔(`layer_rule ... layer_name:shell-popup`).

## 의존성
python3-gobject, gtk3, gtk-layer-shell, pactl(pulseaudio-utils), playerctl, bluetoothctl(bluez), nmcli(NetworkManager), nvidia-smi(GPU 패널만)

## 왜 직접 만들었나
Wayland용 드롭다운 앱 메뉴·볼륨 패널 패키지가 Fedora 저장소에 마땅히 없음(jgmenu는 X11 전용,
pavucontrol은 일반 창). 팝업이 더 늘면 quickshell 같은 위젯 프레임워크로 옮기는 것도 고려.
