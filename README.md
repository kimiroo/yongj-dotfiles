# Desktop baseline — Fedora 45 + Mango

이 시스템을 "기준 데스크톱"으로 만들면서 한 일을 모두 기록합니다.
나중에 dotfiles와 앱 목록으로 정리한 뒤 OS를 새로 설치할 때, 이 문서만 보고
그대로 다시 만들 수 있게 하는 것이 목적입니다.

이 폴더는 **git 저장소**입니다(원격: GitHub `kimiroo/yongj-dotfiles`, 공개). 작업 방법은 아래 "0. 작업 원칙", 새 설치용 앱 목록은
[docs/apps.md](docs/apps.md), 두 번째 컴퓨터(노트북) 설치 순서는 [docs/new-machine.md](docs/new-machine.md).
NixOS로 옮기는 flake 초안: [nix/README.md](nix/README.md).

```
desktop-baseline/
├── README.md        이 문서 (원칙 + 변경 기록 + TODO)
├── docs/apps.md     새 설치용 앱 목록 (셸/WM 관련)
├── stow/            GNU stow 패키지. 홈 디렉터리 구조 그대로, ~/... 자리에 링크로 걸림
│   ├── mango/.config/mango/config.conf
│   ├── quickshell/.config/quickshell/        (바·팝업·런처·클립보드·알림·잠금 화면)
│   ├── swayidle/.config/swayidle/config
│   ├── fuzzel-spotlight/.config/fuzzel-spotlight/   (파일 검색 색인, 런처가 씀)
│   └── ... (모듈마다 폴더 하나: 아래 2장)
├── snapshots/fcitx5/  링크로 못 쓰는 설정의 복사본 (fcitx5는 저장할 때 파일을 새로 만들어 링크가 끊김)
├── system/          /etc 파일 사본 (fstab, updatedb.conf, snapper, dnf actions)
```

**링크 걸기 (새 설치 포함)**: `stow -d ~/.config/desktop-baseline/stow -t ~ $(ls ~/.config/desktop-baseline/stow)`
(`-n -v`를 붙이면 바꾸지 않고 미리 보기. 해제는 `-D`). 대상 자리에 일반 파일이 있으면 stow가 멈추므로 먼저 치울 것.

마지막 갱신: 2026-12-06

---

## 0. 작업 원칙

**진행**
- 먼저 시스템 상태를 확인하고 계획을 설명한 뒤, 확인을 받고 실행한다.
- sudo가 필요한 명령은 정리만 하고 사용자가 별도 터미널에서 실행한다(Claude Code의 `!`로는 sudo 암호를 못 받음).
- 보고는 한국어로, 변경 사항은 diff가 아니라 쉬운 말로. 끝에 사용자가 직접 확인할 것만 짧게.

**기록과 백업 (git)**
- `.bak` 파일은 만들지 않는다. 대신 이 저장소에 커밋한다.
  - stow로 링크된 설정(`~/.config/mango/config.conf` 등)은 그 자체가 저장소 파일이다. 고치기 전 `git status`가
    깨끗한지 보고(아니면 먼저 커밋), 고친 뒤 커밋한다.
  - 링크로 못 쓰는 설정(fcitx5)은 고치기 전/후에 `snapshots/`로 복사해서 커밋한다.
  - 새로 관리할 설정은 `stow/<앱>/.config/<앱>/`로 옮기고 stow로 링크한다.
- 커밋 메시지: `대상: 무엇을 왜` 한 줄(예: `mango: Super+V를 cliphist-paste로`).
- 되돌리기: `git log --follow -- stow/mango/.config/mango/config.conf`로 찾고 `git show <커밋>:<그때 경로>`로
  옛 내용을 꺼낸다(2026-12-06 stow 전환 전 경로는 `snapshots/mango/config.conf`).
- `/etc` 같은 시스템 파일을 고칠 때는 고치기 전 내용과 고친 뒤 내용을 `system/`에 두고 커밋한다.
- 원격(GitHub) 연결과 push는 하지 않는다(사용자가 정할 때까지).
- 2026-12-06 이전의 `.bak` 백업 12개는 날짜를 맞춘 커밋으로 옮긴 뒤 지웠다(`git log`의 첫 13개 커밋).

**모듈**
- 완성됐거나 시제품 수준인 기능은 `stow/<이름>/.config/<이름>/`에 README와 함께 둔다. `~/.config/<이름>`은 stow가
  건 그 폴더로 가는 링크라서 단축키와 systemd 유닛의 경로(`$HOME/.config/<이름>/...`)는 그대로 쓴다.
- 개발하는 동안은 여기 한곳에 모으고, 어느 정도 성숙하면 별도 저장소로 분리를 검토한다.

**설정 규칙**
- Mango: 설치된 버전의 문법(snake_case, 예 `exec_once`)을 확인. 고친 뒤 `mango -c ~/.config/mango/config.conf -p`로
  검사하고 `mmsg dispatch reload_config`로 적용. `bind=` 값 안에는 쉼표를 쓰지 않는다.
- 경로에 사용자 이름을 넣지 않는다(`$HOME`, systemd는 `%h`).
- 한글 입력을 깨뜨리지 않는다(fcitx5 env 줄, 자동 실행 줄, 한/영 전환). fcitx5 설정은 fcitx5를 끈 상태에서만 고친다.
  fcitx5는 한글 입력 전용으로 쓰고, 클립보드 같은 UI 기능에는 쓰지 않는다.
- 그래픽 관련 환경 변수는 Mango `env=`가 아니라 `~/.config/environment.d/`에(4.1 참고).
- 스타일(CSS)은 아직 하지 않는다.

**패키지**
- 탐색 단계라 설치는 망설이지 않는다. 공식 저장소, 관리가 활발한 저장소, 프로젝트 공식 COPR은 자유롭게.
- 관리가 뜸한 개인 COPR은 피한다(필요하면 이유와 함께 묻는다).
- 기능 하나를 위해 패키지를 줄줄이 쌓기보다 간단한 스크립트를 먼저 생각한다.
- DMS는 쓰지 않는다(참고만).

---

## 1. 시스템

| 항목 | 값 |
|---|---|
| OS | Fedora 45 (커널 7.3) |
| 컴포지터 | Mango 0.19.10 (`mangowm`, Terra 저장소) |
| 터미널 | ghostty 1.4.0 (COPR `scottames/ghostty`) |
| 입력기 | fcitx5 5.1.23 + fcitx5-hangul (오른쪽 Alt = 한/영. 왼쪽 Shift 임시 전환(기본값 AltTriggerKeys)은 끔, 12-06) |
| 셸 UI | [Quickshell 0.2.1](stow/quickshell/.config/quickshell/README.md): 바·팝업·런처·클립보드·알림·잠금 화면 (12-07. Waybar·swaync·fuzzel·셸 팝업 대체, 그 모듈들은 git 기록에만) |
| 런처 | Quickshell 런처(Super+Space) + 파일 검색 색인 [fuzzel-spotlight 모듈](stow/fuzzel-spotlight/.config/fuzzel-spotlight/README.md) |
| 알림 | Quickshell 알림 서버(토스트 + 바 종 아이콘의 알림 센터, 방해 금지) |
| 클립보드 | cliphist 0.7.0 + Quickshell 클립보드 창(Super+V → 고르면 바로 붙여넣기) |
| 잠금/유휴 | Quickshell 잠금 화면 + swayidle, 모니터 끄기 wlopm (gtklock·swaylock은 12-07 지움) |
| 스크린샷 | grim + slurp |
| 암호 창(polkit) | mate-polkit |
| 화면 공유 | xdg-desktop-portal-wlr (Mango 기본 portal 설정이 요구) |

## 2. 모듈 (`stow/<이름>/`)

| 모듈 | 위치 | 상태 |
|---|---|---|
| fuzzel-spotlight | `stow/fuzzel-spotlight/` (링크 `~/.config/fuzzel-spotlight`) | 런처의 파일 검색(`f 검색어`, plocate 색인, systemd 타이머). 이름만 옛것 |
| quickshell | `stow/quickshell/` (`~/.config/quickshell`) | 셸 UI(Quickshell/QML): 바, 앱 메뉴, 바 팝업, 런처, 클립보드, 알림, 키보드 전원 메뉴, 디스플레이(밝기·끄기), 잠금 화면 |
| screenshot | `stow/screenshot/` (`~/.config/screenshot`) | 캡처: Super+Shift+S 화면을 멈추고 선택 창(자유/창/모니터/전체), Super+PrtScr 모니터 저장+복사, PrtScr 모니터 복사 |
| wallpaper | `stow/wallpaper/` (`~/.config/wallpaper`) | 배경화면 하나로 바탕화면(swaybg)·잠금 화면(Quickshell)·로그인 화면. `wallpaper set <이미지>` (jxl 등 → PNG). 지금은 Fedora 45 기본(밤) 임시 |
| wine-sni-bridge | `stow/wine-sni-bridge/` (`~/.config/wine-sni-bridge`) | Wine/Proton 옛 트레이 아이콘 → 바 트레이 (외부 단일 파이썬 파일, 커밋 고정) |
| power | `stow/power/` (`~/.config/power`) | 잠금·로그아웃·절전·재부팅·종료. 바 전원 버튼·Super+Shift+Esc 메뉴 + 런처 항목(로그인 때 가능한 것만 생성) |
| caffeine | `stow/caffeine/` (`~/.config/caffeine`) | 잠들지 않게(mugcup 리눅스판). 무기한/프리셋/직접 입력/시각까지, 화면도 켜두기. 바 컵 아이콘 + 팝업 + CLI |
| wireplumber | `stow/wireplumber/` (`~/.config/wireplumber`) | 소리 출력이 조용할 때 잠들지 않게: 모니터 스피커(HDMI/DP)가 깨는 동안 알림 소리 앞부분이 잘리던 것 (12-07) |
| zsh | `stow/zsh/` (`~/.zshrc`, `~/.zshenv`) | 기본 셸: 순수 zsh(프레임워크 없음), 히스토리·자동완성·venv 자동·fzf·제안·색 (12-07) |
| starship | `stow/starship/` (`~/.config/starship*.toml`) | zsh 프롬프트 두 줄(경로·git·venv / ❯), 예전 레포 설정, 바이너리는 `~/.local/bin` (12-07) |
| fastfetch | `stow/fastfetch/` | 새 터미널의 시스템 정보: 시스템·하드웨어·데스크톱 묶음, 정렬, 불필요한 줄(Host·Packages·Theme·Cursor·Locale) 뺌(12-07) |
| session-env | `stow/session-env/` (`~/.config/environment.d`) | systemd 사용자 서비스(Quickshell 등) 환경: PATH 앞에 `~/.local/bin`(런처 폴더 열기 → yazi, 12-07). 로그인 때 읽힘 |
| wine-vdesktop | `stow/wine-vdesktop/` (`~/.config/wine-vdesktop`) | Steam(Proton) 게임을 Wine 가상 데스크톱에서(주 모니터 크기): 포커스를 잃으면 다시 로딩하는 게임용, 한글 입력 유지. 목록에서 골라 켜고 끔 (12-07) |
| yazi | `stow/yazi/` (README만, 설정은 기본값) | 터미널 파일 관리자, `y`로 실행(끝내면 그 폴더로 cd), 바이너리는 `~/.local/bin` (12-07) |

---

## 3. 패키지

### 설치한 것 (사용자가 직접)

`dnf history` 기준.

| 패키지 | 저장소 | 용도 | 비고 |
|---|---|---|---|
| mangowm | Terra | 컴포지터 | Terra를 먼저 추가(`terra-release`) |
| neovim | fedora | 편집기 | |
| ghostty | COPR `scottames/ghostty` | 터미널 | 처음엔 DMS 쪽 COPR(dux-repo)에서 설치 → 2026-12-06 이전(아래 참고). Ghostty 공식 문서에 실린 COPR |
| fcitx5, fcitx5-hangul 등 | fedora | 한글 입력 | |
| ~~vicinae 0.31.0~~ | COPR `quadratech188/vicinae` | 런처 실험 | **삭제함**(패키지+COPR). 5.4 참고 |
| ~~rofi 2.1.0~~ | updates | 런처 실험 | **삭제함**. 5.5 참고 |
| SwayNotificationCenter | fedora | ~~알림 + 기록 패널~~ 12-07부터 안 씀(Quickshell), 제거 예정 | mako/dunst 대신: 지난 알림 목록 패널, Waybar 연동. 4.5 |
| cliphist | fedora | 클립보드 기록 | 이미지 포함, 디스크에 저장. 4.5 |
| xdg-desktop-portal-wlr | updates | 화면 공유/스크린샷 portal | `/usr/share/xdg-desktop-portal/mango-portals.conf`가 ScreenCast/Screenshot에 `wlr`을 지정 |
| mate-polkit | fedora | 관리자 암호 창 | 추가 의존성 없음(306KB). lxpolkit는 GTK2 13MB를 끌고 옴, polkit-gnome/hyprpolkitagent는 Fedora에 없음 |
| grim, slurp | fedora | 스크린샷 | slurp는 portal-wlr의 모니터 선택에도 쓰임 |
| wtype | fedora | 붙여넣기 키 대신 누르기 | Quickshell 클립보드(`scripts/clip`)용 |
| swayidle | fedora | 자동 잠금 | swaylock은 원래 설치돼 있었음 |
| ~~gtklock~~ | fedora | 잠금 화면(12-07 Quickshell로 바꾸고 지움) | swaylock은 원 하나뿐이라 시계·비밀번호 칸이 있는 gtklock으로. 기본 모양(CSS 없음). swaylock-effects는 Terra에만, hyprlock은 둘 다 없음 |
| wlrctl | fedora | 로그인 화면에서 마우스를 주 모니터 가운데로(가상 포인터) | `/usr/local/bin/greeter`. 모니터 모드 전환 때 포인터가 다른 모니터로 밀려나서 |
| wlopm | fedora | 모니터 끄기/켜기 | wlroots output-power 프로토콜(Mango 지원). 컴포지터 무관 |

이미 설치돼 있던 것 중 이번에 쓴 것: `waybar`, `fuzzel`(updates), `plocate`, `python3`, `glib2`(gio),
`xdg-utils`, `localsearch`(GNOME 기본, 사용 안 함).

### 정리 기록 (2026-12-06)

- **삭제**: `dms`, `dms-cli`, `danksearch`, `rofi`, `vicinae` + 이것들만 쓰던 의존성(`matugen`, `numen`,
  `rofi-themes`, `cava`, `libqalculate` 등 21개). COPR `quadratech188/vicinae` 삭제.
- **남김**: `quickshell`(나중에 쓸 수도), `ghostty`. 둘 다 `dnf mark user`로 직접 설치 표시해서
  의존성 정리에 휩쓸리지 않게 함.
- ~~COPR `duxlabs/dms`(+dux-repo)는 ghostty용으로 남김~~ → 아래 "ghostty 출처 이전"에서 삭제.
- **남김**: `niri`와 `~/.config/niri/config.kdl`(이전 시도, 이번 작업과 무관).
- 지운 설정/데이터 폴더: `~/.config/{dms,rofi,vicinae}`, `~/.local/share/vicinae`,
  `~/.local/state/{dms,vicinae}`, `~/.cache/{dms,vicinae}`, `~/.config/niri/dms`,
  `~/.config/systemd/user/niri.service.wants/dms.service`.
  rofi/Vicinae 설정 복사본(`archive/`)도 12-07 지움 → git 기록(rofi `d232d69`, 나머지 `0f334cd`).
- DMS는 앞으로 **사용하지 않음**. 참고용으로만 봄.

### niri, quickshell 삭제 (2026-12-06)

- **먼저 `dnf mark user`**: `waybar fuzzel swaylock playerctl fontawesome-7-free-fonts wl-clipboard jq`. 이것들은 niri의
  (약한) 의존성으로 들어와 있어서, 그냥 `dnf remove niri`를 하면 바·런처·아이콘 글꼴까지 함께 지워질 뻔함.
- `dnf remove niri` → niri, alacritty, xwayland-satellite 삭제. `~/.config/niri`는 git 기록에 남기고 삭제.
- `dnf remove quickshell` → quickshell, cpptrace, jemalloc, libdwarf 삭제(DMS COPR에서 온 마지막 흔적).
  `~/.cache/quickshell`(빈 폴더) 삭제. 이로써 DMS 관련 패키지는 모두 정리됨.
- `fontawesome-7-brands-fonts`는 예상과 달리 남음(다른 패키지가 씀). 그대로 둠.
- 12-07 홈 정리: DMS가 남긴 설정 `~/.config/alacritty/dank-theme.toml`, `~/.config/cava/`(셰이더),
  `~/.local/share/color-schemes/DankMatugen*.colors` 삭제. 옛 캐시 `~/.cache/waybar.log`·`app-menu.log`·`fuzzel`·
  `rofi-entry-history.txt`·`ghostty-template.config.ghostty`·`pip` 삭제. 남겨 둔 것: `~/.steampath`(Steam이 만든
  끊긴 링크, Steam이 다시 씀), gtklock·swaylock(12-07 지움), fontawesome(바 아이콘).

### ghostty 출처 이전, Terra 제한 정리 (2026-12-06)

- Terra에도 ghostty가 있지만 1.3.1(설치본 1.4.0보다 낮음, `ghostty-tip`도 10월 빌드에서 멈춤) → Terra 대신
  COPR `scottames/ghostty`(Ghostty 공식 설치 문서에 실린 곳, F45 1.4.0)로 이전.
  `dnf distro-sync ghostty`로 1.4.0-3(DMS 쪽) → 1.4.0-2(scottames). 버전은 같고 빌드 번호만 달라서
  "다운그레이드"로 표시됨. 설치 용량은 32MB → 122MB.
- Terra `includepkgs` 제한이 패키지 원본 파일(`/usr/share/dnf5/repos.d/terra.repo`, "수정 금지" 파일)을 직접
  고쳐서 걸려 있었음 → 정식 위치 `/etc/dnf/repos.override.d/99-config_manager.repo`로 옮기고,
  `dnf reinstall terra-release`로 원본 파일 복구(`rpm -V terra-release` 깨끗함).
  - 허용 목록: `mangowm scenefx* terra-release`. **`terra-release`를 꼭 넣을 것** — 빼면 제한에 가려
    `terra-release` 재설치/업데이트가 안 됨(처음 시도 때 이걸로 실패).
  - 제한을 두는 이유: Terra 패키지 6천여 개가 열리면 일부 Fedora 패키지가 Terra 버전으로 바뀔 수 있음.
- COPR `duxlabs/dms`(+dux-repo) 삭제. 남은 `quickshell`, `cpptrace`는 업데이트가 끊김(설치는 유지).
- 새 설치 때 순서:
  ```sh
  sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
  sudo dnf config-manager setopt terra.includepkgs="mangowm scenefx* terra-release"
  sudo dnf install mangowm
  sudo dnf copr enable scottames/ghostty && sudo dnf install ghostty
  ```

### 활성 저장소

fedora, updates, fedora-cisco-openh264, rpmfusion-nonfree(nvidia-driver, steam), google-chrome,
rpmfusion-nonfree(+updates; Intel 노트북, `includepkgs=intel-media-driver`, free는 꺼 둠; docs/apps.md),
terra(`includepkgs=mangowm scenefx* terra-release`, `/etc/dnf/repos.override.d/`), COPR `scottames/ghostty`

---

## 4. 설정 변경 기록

### 4.1 Mango — `~/.config/mango/config.conf`

저장소: `stow/mango/.config/mango/config.conf`(링크). 원본은 Mango 기본 설정(`/etc/mango/config.conf`)에서 시작.

문법 메모: 최근 버전은 키워드가 snake_case(`exec_once`). man 페이지가 없어서 기본 설정 파일과
바이너리로 확인함. 고친 뒤 항상 `mango -c ~/.config/mango/config.conf -p`로 검사,
`mmsg dispatch reload_config`로 적용. `spawn_shell`은 셸을 거쳐 `$HOME` 등을 풂.

바꾼 것(이번 작업):

| 줄 | 이유 |
|---|---|
| `exec_once=fcitx5 -d --replace` | **버그 수정.** 원래 `exec_once=exec_once=fcitx5 ...`로 키워드가 두 번 들어가 fcitx5가 자동 실행되지 않았음 |
| ~~`exec_once=waybar`~~ | 12-07 뺌: 바는 Quickshell(`exec_once=qs -d -n`) |
| `bind=SUPER,space,spawn_shell,qs ipc call popups toggle launcher ""` | 메인 런처 (12-07까지 fuzzel-spotlight) |
| ~~`exec_once=swaync`~~ (12-07 뺌: 알림은 Quickshell), `exec_once=/usr/libexec/polkit-mate-authentication-agent-1`, `exec_once=wl-paste --watch cliphist store`, `exec_once=swayidle -w` | 데스크톱 서비스 자동 실행 (4.5) |
| Super+Shift+N, Super+V, Print, Shift+Print, Super+Esc, 미디어 키 | 단축키 (4.5 표) |
| `border_radius=6` → `0` | **NVIDIA 찌꺼기 해결(확정, 2026-12-06).** RTX 4070 Ti SUPER, 드라이버 620.73. 증상: 창 테두리에 하얀 점/선이 붙고, 커서 깜빡임·마우스 이동·포커스 변경 때 같이 바뀌거나 깜빡임. 스크린샷에는 안 찍히고 찍는 순간 사라짐. 원인은 둥근 모서리(Mango는 scenefx로 그림). 애니메이션은 무관(켠 채로 확인) |
| (시도했지만 효과 없음) | `WLR_SCENE_DEBUG_DAMAGE=rerender`, `WLR_RENDER_NO_EXPLICIT_SYNC=1`, `WLR_SCENE_DISABLE_DIRECT_SCANOUT=1`, `WLR_NO_HARDWARE_CURSORS=1`. Mango의 `env=`는 시작 후 적용돼 wlroots 시작 시 읽는 값엔 너무 늦음 → `~/.config/environment.d/*.conf`로 넣어야 함(`/proc/<mango pid>/environ`로 확인). 효과가 없어 파일은 삭제. 단계별 내용은 git 기록(`NVIDIA 찌꺼기` 커밋들) |
| ~~`bind=SUPER,m,quit`~~ | **삭제.** 실수로 세션이 종료되는 것 방지 |
| ~~`bind=Alt,space,spawn,rofi -show drun`~~, ~~rofi `layer_rule` 2줄~~ | **삭제.** 원래 기본 설정에 있던 rofi 관련 줄. rofi 제거 |
| ~~Vicinae/rofi 실험 줄~~ | 실험 중 추가했다가 정리하며 삭제: `exec_once=vicinae server`, Super+Shift+Space(Vicinae), Super+Alt+Space(rofi) |

그대로 둔 것(참고):
- 한글 입력 줄: `xkb_rules_options=korean:ralt_hangul`, `env=XMODIFIERS,@im=fcitx`,
  `env=QT_IM_MODULES,wayland;fcitx`

백업: 작업 전 최초 상태는 git 기록 `git show 0f334cd:archive/mango/config.conf.original`. 중간 백업 7개
(`config.conf.bak-20261206-*`)는 2026-12-06에 삭제. 그 뒤의 단계별 상태는 git 기록에 있음(`git log --follow -- stow/mango/.config/mango/config.conf`).

### 4.2 Waybar — `~/.config/waybar/config.jsonc` (12-07 삭제: Quickshell 바로 대체, 아래는 기록. 파일은 git 기록에)

저장소: `stow/waybar/.config/waybar/config.jsonc`(링크).

2026-12-06 두 번째 정리(첫 설정은 git 기록 `waybar: 첫 설정`)로 필요한 모듈만 남기고 새로 씀.
옵션은 `man waybar-mango-workspaces` 등 설치된 man 페이지 기준.

| 위치 | 모듈 | 설정 |
|---|---|---|
| 왼쪽 | `mango/workspaces` | `hide-empty: true`(창이 있는 태그 + 지금 보는 태그만), 클릭=이동, 오른쪽 클릭=함께 보기 토글 |
| 왼쪽 | `mango/layout` | 현재 레이아웃 기호 `[..]` (Super+N으로 바뀜) |
| 가운데 | `mango/window` | 지금 창 제목, 최대 60자 |
| 오른쪽 | `pulseaudio` | 스크롤=볼륨, 클릭=음소거(`wpctl`; pavucontrol 미설치라 기본값 대신) |
| 오른쪽 | `tray`, `clock` | 기본값. 시계 클릭=날짜 표시 |
| 오른쪽 끝 | `custom/notification` | swaync: 안 읽은 개수 + 종 아이콘, 클릭=알림 패널, 오른쪽 클릭=방해 금지. swaync 문서의 Waybar 예시 그대로(아이콘은 Font Awesome `\uf0f3`/`\uf1f6`) |

- 뺀 것: CPU, 메모리, 네트워크, 온도, 밝기, 배터리, 전원 프로필, idle_inhibitor, `wlr/taskbar`.
- 안 쓴 Mango 모듈: `mango/keymode`(키 모드 안 씀), `mango/language`(한/영은 트레이의 fcitx5 아이콘).
- 창 규칙으로 태그를 강제 지정하는 설정은 넣지 않음.
- 볼륨 아이콘은 Font Awesome 글리프(시스템에 Font Awesome 7 있음). 기본 설정에서 그대로 가져옴.
- 스타일(CSS)은 시스템 기본(`/etc/xdg/waybar/style.css`). 꾸미기는 나중에.
- 적용: `pkill -x waybar` 후 `waybar` 재실행(로그인 시에는 Mango `exec_once=waybar`).

### 4.3 fuzzel — `~/.config/fuzzel/fuzzel.ini` (12-07 삭제: 런처는 Quickshell, 아래는 기록)

저장소: `stow/fuzzel/.config/fuzzel/fuzzel.ini`(링크). 내용은 `terminal=ghostty -e` 한 줄
(터미널 앱을 ghostty로 열기). 모양은 기본값.

꾸밀 수 있는 범위: 글꼴, 색(배경/글자/일치/선택/테두리), 테두리 두께·둥근 모서리, 여백, 줄 간격,
너비·줄 수·위치, 아이콘 테마. CSS·이미지·레이아웃 변경은 불가.

### 4.4 fcitx5

설정 파일(`~/.config/fcitx5/`)은 건드리지 않음. Mango의 자동 실행 줄만 고침(4.1).
한/영 전환: `Hangul` 키(오른쪽 Alt). 확인 결과 정상.

클립보드 애드온(2026-12-06 설정, 스냅샷 `snapshots/fcitx5/conf/clipboard.conf`):
- 원래 켜져 있었음(시작 시 로드). 단축키 **Ctrl+;**(기본값). Mango·ghostty 단축키와 겹치지 않음.
  글자 입력 칸에 포커스가 있을 때만 동작.
- `~/.config/fcitx5/conf/clipboard.conf` 새로 만듦: `Number of entries=20`(기본 5, 최대 30),
  `IgnorePasswordFromPasswordManager=True`(비밀번호 관리자에서 복사한 내용은 기록 안 함).
- 세로 후보 목록(`classicui`의 `Vertical Candidate List`)은 켜지 않음 — 켜면 한자 후보 창까지 세로가 됨.
- 순서: fcitx5 종료(D-Bus `Exit`) → 파일 작성 → `fcitx5 -d --replace`. fcitx5는 종료할 때 설정을 저장하므로
  켜진 상태에서 고치면 덮어써짐.
- 원래 설정은 git 기록 `fcitx5: 기존 한글 입력 설정`. `config`, `profile`(한/영 전환)은 그대로.

---

**2026-12-06 갱신: 클립보드 애드온 끔.** fcitx5 창 모양이 마음에 안 들어 클립보드는 cliphist로 정함.
`~/.config/fcitx5/config`에 `[Behavior/DisabledAddons]` `0=clipboard` 추가(fcitx5를 D-Bus `Exit`로 끈 상태에서
수정 후 재시작). `conf/clipboard.conf`(20개, 비밀번호 제외)는 남아
있지만 쓰이지 않음. 한글 입력(TriggerKeys, profile)은 그대로. 앞으로 fcitx5는 한글 입력 전용.

### 4.5 데스크톱 서비스 (2026-12-06)

알림, 클립보드 기록, 암호 창, 스크린샷, 잠금, 미디어 키. 모두 Fedora 공식 패키지, 설정은 기본값 위주.

| 키 | 동작 | 명령 |
|---|---|---|
| Super+Space | 런처: 앱 찾기, `f `/`` ` `` + 이름 = 파일, 수식 = 계산기(Enter 복사) | `qs ipc call popups toggle launcher ""` |
| Super+Shift+N | 알림 센터 열기/닫기 (바 종 아이콘, 우클릭 = 방해 금지) | `qs ipc call popups toggle notifications ""` |
| Super+V | 클립보드 기록 → 골라 Enter → **바로 붙여넣기** (Shift+Enter 복사만, Ctrl+P 고정, Del 지우기) | `qs ipc call popups toggle clipboard ""` (붙여넣기 `~/.config/quickshell/scripts/clip`, 12-07까지 cliphist-paste 모듈) |
| Super+Shift+Esc | 키보드 전원 메뉴(바 바로 아래 가운데, ↑↓/JK·Enter, L E S H R P) | `qs ipc call popups toggle power-menu ""` |
| Print | 영역 선택 캡처 | `slurp` → `grim` → `~/Pictures/Screenshots/날짜_시간.png` + 클립보드 + 알림. Esc=취소 |
| Shift+Print | 전체 화면(두 모니터) 캡처 | 위와 같음, 영역 선택 없이 |
| Super+Esc | 지금 잠금 | `~/.config/quickshell/scripts/lock` |
| Super+Q, Alt+F4 | 창 닫기 | `killclient` |
| Super+E | 파일 관리자 | yazi(새 Ghostty 창, `stow/yazi`) |
| 볼륨 올림/내림 | 5%씩, 최대 100% | `wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+` |
| 음소거 / 마이크 음소거 | 토글 | `wpctl set-mute @DEFAULT_AUDIO_SINK@/SOURCE@ toggle` |
| 재생/다음/이전 | 재생 중인 앱 제어 | `playerctl play-pause/next/previous` |

- 미디어 키는 수정키 없이 `bind=NONE,XF86AudioRaiseVolume,...`. `mango -p`는 모르는 키 이름을 오류로
  잡아 줌(확인함).
- Mango는 `bind=` 값을 쉼표로 나누므로 셸 명령 안에 쉼표를 쓰지 않음.
- **자동 잠금** `~/.config/swayidle/config` (저장소 `stow/swayidle/`, 링크): 10분 → 잠금, 15분 → 모니터
  끔(`wlopm --off "*"`), 입력 시 켬, 절전 직전 잠금. 잠금은 Quickshell 잠금 화면(`~/.config/quickshell/scripts/lock`, 12-07~. 그 전 gtklock, 처음엔 swaylock).
  잠금이 안 풀리면: Ctrl+Alt+F3 → 로그인 → 아래 "잠금 화면 비상 해제"(quickshell README).
- **cliphist**: 기본값(최대 750개, `~/.cache/cliphist/db`). 비밀번호 관리자 등이 "민감"으로 표시한 복사는
  기록 안 함(`CLIPBOARD_STATE=sensitive`, `wl-copy --sensitive`로 확인). 클립보드는 cliphist 하나로 정함 —
  fcitx5 클립보드는 모양이 마음에 안 들어 끔(4.4).
- **알림**: Quickshell이 알림 서버(`Notifs.qml`). 12-07까지 swaync(지금은 안 씀, 패키지 제거 가능).
- **polkit**: mate-polkit은 `/etc/xdg/autostart`에 항목이 있지만 Mango는 XDG autostart를 실행하지 않으므로
  `exec_once`.
- **화면 공유**: portal-wlr은 설치만. 공유 시작 시 slurp로 공유할 모니터를 클릭해 고름.
  확인: `busctl --user get-property org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop org.freedesktop.portal.ScreenCast AvailableSourceTypes` → `u 3`.

### 4.6 시스템 스냅샷 (snapper) — 완료 (2026-12-06)

디스크: LUKS 위 btrfs, 서브볼륨 `root`(/), `home`(/home), `log`(/var/log), `cache`(/var/cache).
`/boot`는 **별도 ext4**, `/boot/efi`는 vfat (스냅샷 대상 아님).

**구성 (결정: 2026-12-06)**
- 도구: `snapper`(Fedora 공식) + `libdnf5-plugin-actions`(Fedora 공식)로 dnf 설치·업데이트 전후 자동 스냅샷.
  - `python3-dnf-plugin-snapper`는 dnf4용이라 dnf5(Fedora 41+)에서 안 됨.
  - `snapm` + `boom`(Fedora가 미는 방향)은 F45 버전에 btrfs 지원이 없어(LVM/Stratis만) 보류. TODO에 기록.
- root: dnf pre/post 스냅샷만(최근 약 10쌍 보관), 시간별 자동 스냅샷 끔.
  - `/.snapshots`는 root 안쪽이 아니라 **최상위 서브볼륨 `snapshots`**를 fstab으로 마운트. root를 통째로 바꾸는
    되돌리기가 단순해짐.
- home: 시간별 스냅샷(시간별 24개, 일별 7개). 실수로 지운 파일 복구용. 사용자 계정으로 목록 보기 허용.
- log, cache: 스냅샷 안 함(되돌릴 때 로그까지 과거로 가면 원인 추적 불가, 캐시는 다시 받으면 됨).
- 부팅 메뉴에서 스냅샷 고르기(grub-btrfs): **안 씀**. Fedora 공식/Terra에 없음(개인 COPR `zzahkaboom24`나
  소스 설치만 가능). 아래 USB 방식으로 되돌림.
- 시스템 파일(`/etc/fstab`, actions 파일, snapper 설정)은 `system/`에 사본을 두고 커밋.

**되돌리는 방법**
- 파일 몇 개: `snapper -c root undochange <pre>..<post>` 또는 `/.snapshots/<번호>/snapshot/`에서 복사.
  home은 `/home/.snapshots/<번호>/snapshot/`.
- 시스템 전체(정상 부팅이 안 될 때는 Fedora 설치 USB로 부팅해서):
  ```sh
  sudo cryptsetup open /dev/<디스크파티션> luks   # USB에서 부팅한 경우만
  sudo mount -o subvolid=5 /dev/mapper/luks... /mnt   # 최상위 볼륨
  sudo mv /mnt/root /mnt/root.broken
  sudo btrfs subvolume snapshot /mnt/snapshots/<번호>/snapshot /mnt/root
  sudo umount /mnt && reboot
  ```
  Fedora는 fstab과 부팅 설정에서 `subvol=root`라는 **이름**으로 찾으므로 이 방법이 통함.
  `snapper rollback`은 openSUSE 구성 전용이라 쓰지 않음. 문제가 없으면 나중에 `root.broken` 삭제.
- **커널 주의**: `/boot`가 따로라서 스냅샷 이후 설치된 새 커널은 `/boot`에 남지만 되돌린 root에는 그 커널의
  모듈이 없음 → 되돌린 뒤 GRUB에서 **이전 커널**로 부팅(Fedora는 3개 보관). NVIDIA akmod도 그 커널용이 있어야 함.

**적용한 명령** (새 설치 때 그대로. `/etc` 파일의 전후 내용은 `system/`과 git 기록)
```sh
sudo dnf install snapper libdnf5-plugin-actions
sudo snapper -c root create-config /
sudo btrfs subvolume delete /.snapshots && sudo mkdir /.snapshots
sudo mount -o subvolid=5 UUID=<btrfs UUID> /mnt && sudo btrfs subvolume create /mnt/snapshots && sudo umount /mnt
echo 'UUID=<btrfs UUID> /.snapshots btrfs subvol=snapshots,compress=zstd:1,x-systemd.device-timeout=0 0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload && sudo mount /.snapshots && sudo chmod 750 /.snapshots && sudo restorecon -RFv /.snapshots
sudo snapper -c root set-config TIMELINE_CREATE=no NUMBER_LIMIT=20 NUMBER_LIMIT_IMPORTANT=10
sudo snapper -c home create-config /home
sudo snapper -c home set-config TIMELINE_CREATE=yes TIMELINE_LIMIT_HOURLY=24 TIMELINE_LIMIT_DAILY=7 \
  TIMELINE_LIMIT_WEEKLY=0 TIMELINE_LIMIT_MONTHLY=0 TIMELINE_LIMIT_QUARTERLY=0 TIMELINE_LIMIT_YEARLY=0 \
  ALLOW_USERS="$USER" SYNC_ACL=yes
sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
echo 'PRUNENAMES = ".snapshots"' | sudo tee -a /etc/updatedb.conf   # plocate 색인에서 스냅샷 제외
sudo install -m 644 system/etc/dnf/libdnf5-plugins/actions.d/snapper.actions /etc/dnf/libdnf5-plugins/actions.d/
```
- `/etc/snapper/configs/{root,home}`는 root만 읽을 수 있어 사본 대신 위 `set-config` 명령으로 기록.
- `PRUNENAMES`: Fedora 기본 `updatedb.conf`는 `.snapshots`를 제외하지 않아, 그대로 두면 스냅샷마다 root 전체
  파일 목록이 시스템 색인에 중복으로 들어감.

**확인 (2026-12-06)**: `sudo dnf reinstall -y wtype` → `sudo snapper -c root list`에 pre #1 / post #2 한 쌍,
설명 `dnf reinstall -y wtype`, 정리 방식 `number`.

**자주 쓰는 명령**
```sh
sudo snapper -c root list                 # dnf 전후 스냅샷
snapper -c home list                      # home (sudo 불필요)
sudo snapper -c root status 1..2          # 두 스냅샷 사이 바뀐 파일
sudo snapper -c root undochange 1..2      # 그 변경 되돌리기 (파일 단위)
```

## 5. 런처 실험 기록

목표: macOS Spotlight처럼 앱 + 파일을 한 곳에서 찾기. 한글 파일명 검색 필수.
시험 환경: 홈 + `~/tmp_mnt`(NTFS 2개 읽기 전용, 약 12.6만 항목, 한글 이름 4.8만 개).

| 후보 | 결과 | 결론 |
|---|---|---|
| fuzzel + 전체 목록 스크립트 | 동작. 12.6만 항목(17MB)을 넘기느라 0.5~1초 지연, 파일 늘면 더 느림 | 폐기 → 5.1 |
| **fuzzel + plocate (spotlight 모듈)** | 앱 즉시, `f 검색어`로 파일 검색 0.04초, 한글 OK | **채택(시제품)** |
| Vicinae | UX 가장 좋음(창 먼저, 검색 따라옴). 한글 파일명 검색 실패, 색인 느림, 상주 ~440MB | 탈락(삭제) |
| rofi 2.1 | 앱+파일 기본 지원, 가벼움. 한글 입력 사실상 안 됨 | 탈락(삭제) |
| wofi, ulauncher | 앱+파일 한 창 불가 | 후보 제외 |

### 5.1 fuzzel 방식에서 배운 것

- fuzzel(dmenu 모드)은 목록을 처음에 전부 받아야 함 → 입력할 때마다 묻는 실시간 검색 불가.
- 그래서 앱만 바로 띄우고, 파일은 접두어로 요청할 때만 색인에서 검색.
- 매번 훑기(`find`)는 로컬 0.2~0.6초지만 NTFS/NFS/SMB에서 느림 → 색인(plocate) 선택.
- plocate는 이름만 색인, 바뀌지 않은 폴더는 다시 안 읽음 → 홈+NTFS 25만 항목 갱신 0.7초.

### 5.2 Spotlight/Everything이 빠른 이유 (조사 메모)

- macOS: FSEvents(커널의 디스크 변경 기록) + 상주 색인 데몬(mds). 검색은 색인에만 물음.
- Windows Everything: NTFS MFT를 통째로 읽고 USN Journal로 변경만 반영. 네트워크 폴더는 주기적으로 훑음.
- Linux: 일반 사용자용 디스크 변경 기록이 없음. inotify는 폴더마다 감시(많으면 무거움),
  fanotify는 디스크 전체 감시 가능하지만 root 필요. GNOME LocalSearch/KDE Baloo가
  Spotlight 같은 구조지만 범위를 좁게 잡음.

### 5.3 앞으로 NFS/SMB를 붙일 때

- 마운트 위치를 spotlight 모듈의 `external_roots`에 추가(30분 주기 색인).
- 시스템 plocate는 기본 설정에서 NFS/CIFS를 건너뜀.
- 갱신이 느리면 주기를 늘리거나, 서버(리눅스라면)에서 색인을 만들어 가져오는 방법 검토.

### 5.4 Vicinae 메모

- 설치: `dnf copr enable quadratech188/vicinae && dnf install vicinae` (공식 문서 안내 COPR, F45 빌드 활발)
- 설정 `~/.config/vicinae/settings.json` (삭제됨 → `git show 0f334cd:archive/vicinae/settings.json`). 바꾼 것:
  `search_files_in_root: true`, `consider_preedit: true`(한글 조합 중 검색),
  `telemetry.system_info: false`, `input_server.enabled: false`
- **주의**: 입력 서버(`vicinae-input-server`)는 `cap_dac_override` 권한으로 모든 키보드/마우스
  입력을 읽음(붙여넣기·스니펫용) → 꺼 둠. 패키지에 바이너리는 남아 있음.
  텔레메트리는 끄기 전 첫 실행 때 시스템 정보를 한 번 보냄.
- 파일 색인: 숨김 폴더까지 전부 훑음(홈만 3분), 한글 검색어는 엉뚱한 결과.
- **2026-12-06 삭제함** (패키지, COPR, 설정, 데이터, Mango 줄).

### 5.5 rofi 메모

- 설정 `~/.config/rofi/config.rasi` (삭제됨, `archive/rofi/`도 12-07 지움 → `git show d232d69:archive/rofi/config.rasi`): `combi`(drun + recursivebrowser),
  아이콘, 터미널 ghostty, 숨김/Windows 시스템 폴더 필터.
- 입력기 연동 기능(text-input-v3)은 들어 있지만 실제로 한글 입력이 사실상 안 됨.
- **2026-12-06 삭제함** (패키지, 설정, Mango 줄).

---

## 6. TODO

### 6.1 집에서 직접 확인할 것 (원격으로 못 본 것)
**단축키** (전체 표: [docs/keybindings.md](docs/keybindings.md))
- [ ] Super+1~9 태그 가기 / Super+Shift+1~9 창 보내기 / Super+Ctrl+←/→ 태그 전환 / Super+Ctrl+Shift+←/→ 창 들고 이동
- [ ] Super+H/J/K/L·Super+방향 포커스, Super+Shift+(HJKL/방향) 창 자리 바꾸기
- [ ] Super+,/. 모니터 포커스, Super+Shift+,/. 창을 옆 모니터로
- [ ] Alt+Tab 썸네일 패널: 포커스된 모니터의 지금 태그 창만 나오는지, 한 번 톡 치면 직전 창(최근 사용 순)인지, 제목 막대 두 줄
- [ ] Super+Backspace 직전 창 왕복
- [ ] Super+` 드롭다운 터미널: 위쪽 가운데 70%×50%, 다시 누르면 숨김, 다른 태그에서도 같은 창
- [x] 드롭다운 Hibernate·모니터 끔 뒤(12-07 다시 고침, 확인됨: 열린 채 Hibernate하면 틀어진 채 남지만 다시 열면 제자리·내용 유지): 모니터가 빠졌다 붙으면 Mango가 창을 옮기면서 가운데에서 틀어지거나
  "태그는 있는데 안 보이는" 상태로 굳고 두 번째 창이 생겼음(kanshi에서 닫던 첫 방법은 다른 경우를 놓침) → Super+` 가
  `~/.config/mango/scripts/dropdown`을 거쳐, 누를 때마다 굳은·여분 창을 닫고 보여 줄 때 크기·위치를 다시 맞춤.
  확인: Hibernate 뒤 Super+` 가 위쪽 가운데에 하나만
- [ ] **반투명·흐림(12-07)**: 터미널 뒤가 흐리게 비침(Mango `blur_optimized=0` = 실제 뒤 창까지), 상단바는 Quickshell이
  바탕화면을 직접 흐림(`components/BarBackdrop.qml`, 깜박임 없음). 시험: `wallpaper set ~/.config/wallpaper/blur-test.png`
  → 밝은 줄 위 글씨가 읽히는지 → 원래 이미지로 다시 `set`. 바탕화면을 바꾸면 상단바도 따라 바뀌는지
- [ ] 팝업·메뉴·토스트 불투명(12-07, Mango `blur_layer=0`): 글씨, 호버 깜박임 없음, 네트워크 팝업 글씨 모두 일반 글꼴
- [x] 너무 어두운 글씨(256색 회색 240 등)가 터미널에서 읽힘(Ghostty `minimum-contrast = 3`, 12-07)
- [ ] `wine-vdesktop`(12-07): 블루 아카이브 포커스 잃어도 로딩바 없음·한글 입력 확인됨. 새 게임에 쓸 때 목록에서 골라 켜기
- [ ] Super+F 전체 화면, Super+T/Enter 터미널, Super+Shift+Escape 전원 메뉴(마우스 있는 모니터에 뜨는지)
- [ ] 앱에 돌려준 키: 브라우저 Ctrl+1~9 탭, 글 입력 중 Ctrl+←/→ 단어 이동
- [ ] 가운데 클릭: 선택한 글자가 붙여넣어지지 않음, 링크 가운데 클릭 = 새 탭

**캡처**
- [ ] Super+Shift+S 선택 창: Region 드래그, Window 클릭(터미널은 가려져도 온전히, Firefox는 보이는 영역), R W M A 키
- [ ] PrtScr / Shift+PrtScr 클립보드(모니터 / 두 모니터 한 장), Super+(Shift+)PrtScr 저장, 알림 Open 버튼
- [ ] 카카오톡·Steam 등 XWayland 창을 Window로 찍기

**Quickshell 팝업** (12-07 전환, 원격으로 모양만 확인)
- [ ] 앱 메뉴: 분류 호버 → 옆 하위 메뉴(대각선으로 옮겨도 안 바뀌는지), ↑↓ → ← Enter, 앱 실행. 한글 검색은 12-07 확인됨
- [ ] 볼륨 슬라이더·음소거·출력 장치·앱별 볼륨 / 블루투스 연결·Scan·Pair / 미디어 재생·탐색
- [ ] 네트워크: 유선 우클릭 속도, Wi-Fi On/Off·Rescan·암호 입력 연결 / 카페인 Disabled·입력칸·프리셋 / 전원 각 항목
- [ ] **Quickshell 바**(12-07, Waybar 대체): 두 모니터 모두 뜸, 태그 클릭/우클릭, 레이아웃 클릭, 음악, 볼륨 휠/우클릭(음소거),
  네트워크 우클릭(IP), 블루투스 우클릭(켜기/끄기), 카페인 아이콘 갱신, 다크 모드, 알림 종, 시계 클릭(날짜), 전원
- [ ] 트레이: 스팀·카톡·NGS 아이콘, 좌클릭 = 앱 동작, 우클릭 = 우리 스타일 메뉴(하위 메뉴는 옆에), 메뉴가 창 위에 뜨는지
- [ ] 전체 화면 게임에서 바가 가려지는지
- [x] **wine-sni-bridge 패치 적용**: 12-07 11:30 로그인 때 시작된 것이 이미 패치된 파일(01:46 수정)로 돌고 있음 — 따로 재시작 필요 없음(로그인마다 Mango `exec_once`가 시작)
  → 앱 실행 → 트레이 아이콘이 흰 창 대신 각자 그림인지(실행 중에 다시 시작하면 Wine이 아이콘을 따로 큰 창으로 띄움)
- [ ] Wine 트레이 아이콘 우클릭 → 그 앱 자체 메뉴가 뜨는지
- [ ] 카카오톡 떠 있는 창: Bottles → KakaoTalk 병 → 설정 → 환경 변수에 `SteamGameId` = `kakaotalk` 추가 후 카톡 다시 실행
  (soda 러너는 Proton 계열이라 창 이름이 `steam_proton` → 이 변수로 `steam_app_kakaotalk`이 됨, 규칙은 `kakaotalk` 포함 이름)
- [ ] Wi-Fi 암호 연결(핫스팟, WPA3) 다시
- [ ] 로그인 후 바가 뜨는지(이제 `systemctl --user start quickshell`로 시작, 죽으면 자동 재시작)
- [ ] 바의 한/EN 배지가 한영 키를 따라 바뀌는지, 클릭 전환
- [ ] 볼륨 팝업: Apps에 재생 중인 앱(게임·Firefox) 표시(12-07 수정), LG ULTRAGEAR ↔ BM22LH 전환(소리 따라가는지), 우클릭 숨기기·Hidden에서 되살리기
- [ ] Wi-Fi(노트북/무선 쓸 때): 우클릭 → 끊기·잊기·자동 연결, 암호 입력 줄의 Auto, 저장된 망에 "Saved, nn%"(자동 연결, 지금 안 붙음)·"Manual, nn%"(자동 연결 꺼짐)
- [ ] 팝업을 바깥(예: ghostty) 클릭으로 닫으면 마우스를 안 움직여도 그 창에 바로 타이핑되는지
- [ ] 팝업 열린 채 다른 모니터 클릭 → 닫힘, 열릴 때 작은 상자 안 보임, 팝업끼리 빠르게 바꿔도 깜빡임 없음(12-07 이중 버퍼 구조)
- [ ] 다시 로그인 후 `qs`가 자동으로 뜨는지(Mango `exec_once=qs -d -n`)

**팝업·셸**
- [ ] 팝업 전체: 줄 호버(배경 + 왼쪽 파란 띠), 현재 항목(띠만), 클릭 동작
  - [ ] `/yongj` 앱 메뉴: 분류 호버 → 앱 목록·아이콘, 앱 실행(12-06 클릭 삼킴 버그 수정 후)
  - [ ] 볼륨: 슬라이더·출력 장치 바꾸기·앱별 볼륨 / 미디어: 재생 제어·탐색 막대
  - [ ] 블루투스: 기기 연결·페어링 / 네트워크: Wi-Fi 암호 입력·연결, Wi-Fi 한 목록: 연결됨(파란 띠, "Connected, nn%")·저장됨("Saved, nn%")·나머지 순인지
- [ ] 전원 메뉴: 모양, Lock 실행 (Log out은 지금 GDM으로 돌아감)
- [ ] 카페인: 패널, 우클릭 토글, `1m` 타이머 끝 알림, 켠 채 10분 넘겨도 안 잠기는지
- [ ] GTK 테마: 라이트/다크 전환 시 GTK3·GTK4 앱 색과 직각, Firefox(재시작 후) 색
- [ ] 잠금 화면(Quickshell, 12-07): Super+Esc → 클릭/키 → 비밀번호 틀림 "Wrong password" → 맞으면 풀림, 두 모니터 다 덮임, 10분 자동 잠금·절전 전 잠금
- [ ] 모니터 절전에서 깨어난 뒤 배치 유지(kanshi 프로필)
- [ ] 로그인 직후 `power init` 실행됨(런처에서 "reboot" 등 전원 항목이 찾아짐, 앱 메뉴 맨 아래 Power)
- [ ] Wine/Proton 트레이: 다리 프로그램 자기 창이 4번 태그에 깔리던 문제 → 특수 태그 0에 숨기는 규칙(12-06, 가짜 아이콘으로 확인).
  Alt+Tab 목록에 `wine-sni-bridge`가 끼는지 확인. 주의: 게임 실행 중에 다리를 재시작하면 Wine이 다시 붙지 않고 옛 작은 창을 띄움 → 게임 재시작
- [ ] Wine/Proton 트레이(`stow/wine-sni-bridge`): 카카오톡·넥슨 NGS 아이콘이 따로 큰 창 대신 Waybar 트레이에 뜨는지, 좌/우클릭 동작, 아이콘 색
- [ ] 부팅 화면(12-07, `system/etc/default/README.md`): GRUB·디스크 암호 화면이 네이티브 해상도, initramfs 176→71MB 뒤 검은 화면 짧아짐(`systemd-analyze` loader 7.4초였음), GRUB 메뉴는 Shift/Esc로만

### 6.2 남은 할 일
**정할 것**
- [x] 남은 Alt 키 정리(12-07): Super로 옮김(Super+M 최대화, Super+Shift+F 가짜 전체 화면, Super+Shift+Space 띄우기,
  Super+- 스크래치패드, Super+R 조절 모드 = 방향 크기·Shift+방향 이동, 설정 다시 읽기는 Super+Shift+R), 스크롤러·dwindle·틈 키 삭제. 남김: Alt+F4, Alt+Tab. 써 보며 조정(docs/keybindings.md)
- [ ] 단축키 써 보고 정하기(타일링 처음이라 보류, 12-07): ① i3식 Super+Shift+방향 = 띄운 창이면 옮기기(Mango의 move_client는
  띄운 창을 안 옮김 → 작은 스크립트 필요) ② 손이 꼬이는 Super+Ctrl+Shift+←/→ 지우기(Super+Shift+숫자로 충분) ③ 조절 모드에 Space 띄우기·O 항상 위
- [x] 카페인 우클릭: 지금 동작 유지(꺼짐↔무기한, 12-07 결정)

**Quickshell로 옮기기** (`stow/quickshell`, 12-07 시작)
- [x] 1 앱 메뉴(MATE식 옆 하위 메뉴, 검색) · [x] 2 바 팝업 8개
- [x] 3 런처(앱 + `f `/`'` 파일 검색) + 클립보드 기록, 12-07
- [x] 4a 바 교체: Waybar → Quickshell 바(트레이 + 우리 스타일 트레이 메뉴), 12-07. 툴팁은 아직 없음
- [x] 4b 알림(swaync 대체) + 키보드 전원 메뉴 + 정리: `stow/waybar`·`swaync`·`fuzzel`·`shell-popups`(popupd)·`cliphist-paste` 삭제(12-07, git 기록에 있음)
- [ ] **12-07 전환 확인**(한 번에): Super+Space 앱 실행·한글 입력·`f 이름` 파일 열기·Ctrl+Enter 폴더 / Super+V 붙여넣기(터미널은
  Ctrl+Shift+V)·Shift+Enter·Del / `notify-send hi` 토스트(오른쪽 위, 6초, 호버 시 유지)·종 숫자·센터 Clear all·방해 금지(종에 빗금)·
  `notify-send -u critical` 안 사라짐 / Super+Shift+Esc ↑↓·글자 키 / Super+Shift+S 선택 창 / 바 모니터 아이콘(밝기·끄기)
- [x] 패키지 정리(사용자, 12-07 완료): `sudo dnf remove waybar SwayNotificationCenter fuzzel` (texlive-phosphoricons는 12-07 설치했다 지움)
- [x] 바 툴팁(12-07) + 전체 화면일 때 알림 자동 조용(위급만)
- [x] 디스플레이 버튼 휠 밝기 버벅임(12-07 고침): 휠 칸을 0.15초 모아 한 번에, 읽지 않고 아는 값(호버 때 읽음)에 더해 `display set`, 밀린 쓰기는 최신 값만(latest wins). 1.5초 뒤 다시 읽어 확인
- [ ] 확인: 휠을 빠르게 돌려도 밝기가 바로 따라오고 멈추면 끝나는지, 툴팁 % 즉시 바뀌는지, 팝업 슬라이더 드래그
- [ ] 툴팁 확인: 항목마다 0.5초 뒤 뜨고 떼거나 클릭하면 사라지는지, 디스플레이 툴팁 밝기 %(휠 뒤 갱신), 트레이(스팀·카톡) 툴팁 / 게임·영상 전체 화면 중 보통 알림 안 뜨고 소리 없음, 위급은 뜸
- [x] CPU·GPU·메모리 팝업 다시 꾸밈(12-07): 같은 틀·고정 너비, 숫자 칸, 상위 앱, Overview/Processes 탭, GPU 정렬 전환
- [ ] 확인: 탭 전환, Processes 스크롤, GPU 앱 기본 [3D] 순(게임이 맨 위), 클릭 → [VRAM] 순
  (12-07 보고: GPU 팝업은 열 때 너비가 고정 안 되고 더 넓어지기도 함 — 값 길이에 따라 늘어남. 개편 때 너비 고정)
- [ ] Mango 전용 Quickshell 연동은 없음(태그·창 정보는 `mmsg`로). Mango 쪽 IPC가 굳으면 생길 수 있음 — 지켜보기

**시도해 볼 것** (자세한 건 [docs/keybindings.md](docs/keybindings.md) "Good to know")
- [ ] 창 묶기(그룹, 탭 막대): 창을 많이 여는 습관용. 키 후보 Super+Ctrl+HJKL 묶기 · Super+W 전환 · Super+Ctrl+U 빼기
- [ ] `focus_window_or_workspace`: 그 방향에 창이 없으면 옆 태그로 넘어가는 HJKL
- [ ] `view_insert`(빈 태그 끼워 넣기), `toggle_special_tag`(타일 스크래치패드)
- [ ] VS Code 설치 시 `"editor.selectionClipboard": false` (가운데 드래그 = 세로 블록 선택, 윈도우처럼). 시스템 쪽 가운데 클릭 붙여넣기는 Mango `disable_middle_paste=1`로 끔

**그 밖에**
- [x] VPN/WireGuard(12-07): `newyork` 가져와 연결됨. 팝업 VPN 줄 클릭 = 연결/끊기, 우클릭 = Connect/Disconnect·Auto-connect.
  가져오기는 명령줄(`nmcli connection import type wireguard file <이름>.conf`, 이름 15자 이하). **`.conf`에 `DNS =`가 있으면**
  NetworkManager가 `ipv4.dns-search ~`(모든 이름 찾기를 VPN DNS로)를 붙임 → DNS 서버가 AllowedIPs 밖이면 WireGuard가 버려
  전체가 먹통 → `nmcli connection modify <이름> ipv4.dns "" ipv4.dns-search ""`. 키가 들어 있어 `.conf`는 저장소에 안 넣음.
  암호를 매번 묻는 VPN은 미지원
- [x] **zsh 설정**(12-07): 순수 zsh + Starship 설치·링크, 기본 셸 zsh(`chsh`), 시작 0.04초. [stow/zsh/README.md](stow/zsh/README.md)
- [ ] 다시 로그인 후 새 Ghostty 창이 zsh로 열리는지(세션의 `$SHELL`이 로그인 때 정해짐), Tab 완성·Ctrl+R·제안·venv 자동
- [ ] 새 설치용 앱 목록: 셸/WM 12-07 갱신([docs/apps.md](docs/apps.md)), 결정됨(12-07): 파일 관리자 yazi, 새 설치는 최소 설치 또는 NixOS, android-tools만 남김, MTP·SMB = gvfs
- [ ] NFS/SMB 붙인 뒤 spotlight `external_roots` 추가
- [x] git 원격 저장소(12-07): https://github.com/kimiroo/yongj-dotfiles (공개). 비밀(WireGuard 설정·키 등)은 절대 넣지 않음
- [x] Hibernate 준비(12-07): 디스크 스왑파일 32G(`/swap`, btrfs 서브볼륨, SELinux swapfile_t) + dracut resume, `CanHibernate=yes`, 런처·메뉴에 Hibernate 생김
- [x] 확인(12-07): 실제 Hibernate → 꺼짐 → 디스크 암호 → 창·앱 그대로
- [ ] 캡처 개선 (`stow/screenshot`):
  - [x] "누른 순간 고정"(12-07): Super+Shift+S 누르는 즉시 전체를 찍어(0.1초) Quickshell `Freeze.qml`이 모니터마다 덮음(화면 멈춤),
        그 위에서 선택 창·Region 드래그. Region/Monitor/All은 그 사진에서 자름. Window는 (b) 지금처럼 창 단위 캡처로 결정
  - [ ] 확인: 영상·툴팁이 누른 순간 그대로 찍히는지, Region 드래그(크기 표시), Esc·바깥 클릭 취소, 두 모니터, R W M A
  - [ ] GNOME식 창 고르기: 창마다 `grim -T` 미리보기를 격자로 펼쳐 고르기. Firefox는 Mango 0.19에서 창 단위 캡처가
        `Invalid stride`로 실패해 미리보기가 보이는 부분만 → Mango 수정 후가 나음

**sudo·설치가 필요한 것**
- [x] 로그인 화면 GDM → greetd + **Quickshell 그리터**(12-07 적용, greetd 켜짐·GDM 꺼짐). 잠금 화면도 Quickshell.
  설치·되돌리기는 [system/etc/greetd/README.md](system/etc/greetd/README.md). 배경 이미지는 임시(Fedora 45 기본, 밤)
- [x] 업데이트(12-07): 커널 7.3.7 실행 중, kmod-nvidia 620.73.04 빌드됨, 남은 업데이트 없음. akmods-shutdown 켜짐,
  NVIDIA 빌드 알림 설치됨(`system/usr/local/libexec/akmods-notify` 등; 시험: `sudo /usr/local/libexec/akmods-notify start test` → `done test`)
- [ ] 기다리는 것
  - [ ] 둥근 모서리 다시 켜기: scenefx PR #208(NVIDIA 셰이더 정밀도) 병합 → scenefx·`mangowm` 갱신 후 `border_radius=6` 시험.
    https://github.com/wlrfx/scenefx/pull/208 , https://github.com/mangowm/mango/issues/1196 (12-06 기준 리뷰 없음·충돌)
    켤 때 같이: 캡처 Window(멈춘 사진에서 자르기)의 모서리 깎기 반지름 맞추기(`stow/screenshot`, `border_radius`를 그대로 씀 —
    실제 둥근 창에 대 보면 1~2px 어긋날 수 있음; 테두리 안쪽을 자르니 반지름 − `borderpx`가 맞을 수도)
  - [ ] `snapm`/`boom`에 btrfs 지원이 들어오면 snapper 대신 검토(Fedora 공식 방향)
  - [ ] Mango가 Firefox 창 단위 캡처(`Invalid stride`)를 고치면 캡처 Window·GNOME식 창 고르기 다시 보기

### 6.3 결정 기록
- 로그인 화면(12-07 갱신): gtkgreet 대신 **Quickshell 그리터**로 — 셸·잠금 화면과 같은 모양, 꾸미기 쉬움.
  처음 결정(12-06): **GDM → greetd + gtkgreet**. gtklock이 gtkgreet를 바탕으로 만든 잠금 화면이라 구조가 같고
  둘 다 GTK + CSS → 잠금/로그인 모양 통일. Fedora 패키지에 예시 CSS `/etc/gtkgreet/gtkgreet.css`. 후보였던 것:
  tuigreet(터미널 화면), sddm(Qt, QML 테마라 나머지 CSS와 따로 놂), ReGreet·nwg-hello(Fedora/Terra에 없음).
  꾸며 보고 너무 단순하면 SDDM으로 바꿀 수 있음(둘 다 GDM 끄고 켜는 방식)
- 꾸미기 방향: 직각 모서리, 미니멀 + 모던 한 방울. 셸 UI 다크, GTK 앱 라이트 기본 + 다크 토글, 터미널은 팔레트 제외
  (`plain` 기본). 무채색 + 강조색 NixOS 파랑(다크 `#7ebae4`, 라이트/채움 `#5277c3`). 글꼴 Pretendard / CodexMono([docs/fonts.md](docs/fonts.md))
- Mango 이름표 한글 자모 분리(ㅊㅚㅅㅗ): Mango가 글꼴 설치 전부터 떠 있던 탓 → 재로그인으로 해결. 새 글꼴을 깔면 재로그인

### 6.4 완료
- [x] 단축키 1차 정리(12-06): Super 중심(i3 + 윈도우 습관), 태그·포커스·모니터·Alt+Tab 썸네일 패널·드롭다운 터미널·캡처, 앱 키 돌려줌
- [x] Wine/Proton 트레이 → Waybar (`stow/wine-sni-bridge`, 12-06. snixembed는 방향이 반대라 폐기)
- [x] 캡처 새로 만듦(`stow/screenshot`): 자유 선택/창/모니터/전체, 선택 창 팝업
- [x] 꾸미기: fontconfig, 공통 팔레트(`stow/theme`), GTK 라이트/다크 토글(`stow/gtk-mode`), GTK 테마 Baseline(-dark)(`stow/gtk`),
  Waybar·fuzzel·swaync·Mango 테두리/간격, gtklock, ghostty(`plain`/`baseline`), Mango 이름표(탭·Alt+Tab·그룹)
- [x] 셸 팝업(`stow/shell-popups`, 상주 데몬): 앱 메뉴·CPU/GPU/메모리·볼륨·블루투스·네트워크·미디어·전원·카페인, 한 모양으로 통일
- [x] 전원 메뉴(`stow/power`), 카페인(`stow/caffeine`), 모니터 배치(kanshi + `monitor-save`)
- [x] `bind=SUPER,m,quit` 삭제, Vicinae/rofi/DMS 흔적 정리 (3장)
- [x] snixembed 빌드 재료(`vala gtk3-devel libdbusmenu-gtk3-devel`) 지움 (12-07 확인)
- [x] 태그 표시: 1~4 늘, 5 이상은 창이 있거나 보고 있을 때만 (Quickshell 바, 12-07)
- [x] Waybar 모듈 정리 (4.2), 데스크톱 서비스: 알림·클립보드 기록·polkit·스크린샷·잠금/유휴·미디어 키·화면 공유 portal (4.5)
- [x] 클립보드는 cliphist + cliphist-paste 모듈, fcitx5 클립보드 애드온 끔
- [x] 백업을 git으로, 설정 복원을 GNU stow 링크 방식으로 (0장), Mango 백업 파일 정리
- [x] ghostty 출처 COPR `scottames/ghostty`, Terra `includepkgs` 이동, DMS COPR 제거, quickshell 삭제 (3장)
- [x] snapper: root는 dnf 전후 자동 스냅샷, home은 시간별 (4.6)

## 7. 참고 자료

- Mango: https://github.com/mangowm/mango , https://wiki.archlinux.org/title/MangoWM
  (Arch 위키 예시는 `exec-once` 등 옛 문법 섞임), https://wiki.archcraft.io/docs/wayland-compositors/mangowc
- fuzzel: https://man.archlinux.org/man/fuzzel.1
- rofi: https://github.com/davatorium/rofi , https://github.com/adi1090x/rofi (테마 모음)
- Vicinae: https://docs.vicinae.com/install/linux , https://docs.vicinae.com/file-search
