# cliphist-paste

윈도우 Win+V처럼: 단축키 → 클립보드 기록 목록 → 고르면 **지금 창에 바로 붙여넣기**.

- 목록: cliphist 기록을 fuzzel로 띄움. 글자와 이미지 모두. 재부팅해도 남음
- 고르면 클립보드에 넣고 붙여넣기 키를 대신 눌러 줌(`wtype`)
  - 터미널(ghostty, foot, kitty 등)이면 **Ctrl+Shift+V**, 그 밖의 앱이면 **Ctrl+V**
  - 터미널인지는 Mango에 지금 창의 app_id를 물어서 판단(`mmsg` + `jq`). 다른 컴포지터에서는 항상 Ctrl+V
- Esc = 취소(클립보드 안 건드림)

## 필요한 것

| 프로그램 | Fedora | Arch | Debian/Ubuntu |
|---|---|---|---|
| cliphist | `cliphist` | `cliphist` | `cliphist` |
| wl-clipboard (`wl-copy`, `wl-paste`) | `wl-clipboard` | `wl-clipboard` | `wl-clipboard` |
| fuzzel | `fuzzel` | `fuzzel` | `fuzzel` |
| wtype | `wtype` | `wtype` | `wtype` |
| jq (Mango에서 터미널 판별) | `jq` | `jq` | `jq` |

컴포지터가 virtual-keyboard 프로토콜을 지원해야 함(wlroots 계열, Mango, Hyprland, niri 등).

## 설치

1. 이 폴더를 `~/.config/cliphist-paste`에 둔다.
2. 기록 수집을 로그인 시 실행:
   ```ini
   # Mango
   exec_once=wl-paste --watch cliphist store
   ```
3. 단축키:
   ```ini
   # Mango (~/.config/mango/config.conf)
   bind=SUPER,v,spawn_shell,$HOME/.config/cliphist-paste/cliphist-paste
   ```
   ```ini
   # Hyprland
   exec-once = wl-paste --watch cliphist store
   bind = SUPER, V, exec, $HOME/.config/cliphist-paste/cliphist-paste
   # Sway
   exec wl-paste --watch cliphist store
   bindsym $mod+v exec $HOME/.config/cliphist-paste/cliphist-paste
   ```
   ```kdl
   // niri
   spawn-at-startup "sh" "-c" "wl-paste --watch cliphist store"
   Mod+V { spawn "sh" "-c" "$HOME/.config/cliphist-paste/cliphist-paste"; }
   ```

## 설정 (환경 변수, 선택)

- `CLIPHIST_PASTE_TERMINALS`: Ctrl+Shift+V를 보낼 app_id 정규식(대소문자 무시).
  기본 `ghostty|foot|kitty|alacritty|wezterm|konsole|gnome-terminal|ptyxis|xterm`
- `CLIPHIST_PASTE_DELAY`: fuzzel이 닫히고 원래 창으로 포커스가 돌아올 때까지 기다리는 시간(초). 기본 `0.15`.
  붙여넣기가 가끔 안 되면 늘려 볼 것.

목록 모양은 `~/.config/fuzzel/fuzzel.ini`에서.

## cliphist 메모

- 기록: `~/.cache/cliphist/db`, 기본 최대 750개
- 비밀번호 관리자 등이 "민감"으로 표시한 복사는 기록 안 함(`CLIPBOARD_STATE=sensitive`)
- 전체 삭제: `cliphist wipe`. 하나 삭제: `cliphist list | fuzzel --dmenu | cliphist delete`

## 한계

- 붙여넣기 단축키를 흉내 내는 방식이라, Ctrl+V를 다른 뜻으로 쓰는 앱에서는 그 앱의 동작이 실행됨
  (예: GUI vim 일반 모드). 터미널 안 vim은 Ctrl+Shift+V가 가므로 대부분 괜찮음.
- Mango 외 컴포지터에서는 터미널 판별이 없어 항상 Ctrl+V. 필요하면 스크립트의 `app=` 부분에
  그 컴포지터의 "지금 창" 조회 명령을 추가(Hyprland: `hyprctl activewindow -j | jq -r .class`,
  niri: `niri msg -j focused-window | jq -r .app_id`).

## 파일

```
cliphist-paste/
├── README.md        이 문서
└── cliphist-paste   본체 (POSIX sh)
```
