# 새 설치용 앱 목록 (초안) — 셸/WM 관련만

기준: 2026-12-06 시스템. `dnf history`에서 직접 설치한 것 + 실제로 쓰는데 다른 패키지에 딸려 들어온 것.
DMS, niri, 실험하다 지운 것(rofi, Vicinae)은 뺐다. 브라우저/게임/개발 도구 등 셸·WM과 무관한 앱은 아직 다루지 않음.

> **주의**: `waybar`, `fuzzel`, `swaylock`, `playerctl`, `fontawesome-7-free-fonts`, `wl-clipboard`, `jq`는 원래
> niri의 의존성으로 들어와 있었다(2026-12-06에 `dnf mark user` 후 niri 삭제). 새 설치에서는 반드시 직접 적을 것.

## 1. 저장소 준비

```sh
# Terra: mangowm만 쓰도록 허용 목록 제한 (terra-release는 꼭 포함)
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
sudo dnf config-manager setopt terra.includepkgs="mangowm scenefx* terra-release"
# ghostty: Ghostty 공식 문서에 실린 COPR
sudo dnf copr enable scottames/ghostty
```

## 2. 패키지

### Terra
| 패키지 | 용도 |
|---|---|
| mangowm | 컴포지터 (scenefx는 Fedora 공식에서 의존성으로) |

### COPR `scottames/ghostty`
| 패키지 | 용도 |
|---|---|
| ghostty | 터미널 |

### Fedora 공식
| 패키지 | 용도 | 비고 |
|---|---|---|
| quickshell | 셸 UI: 바·팝업·런처·클립보드 창·알림·잠금 화면 (`stow/quickshell`) | 12-07부터. waybar·fuzzel·SwayNotificationCenter 대체 |
| fontawesome-7-free-fonts | 바 아이콘 글꼴 | |
| wlrctl | 로그인 화면에서 마우스를 주 모니터 가운데로 | |
| ddcutil | 모니터 밝기(DDC/CI, 바 디스플레이 팝업) | 선택 |
| fcitx5, fcitx5-hangul, fcitx5-configtool, fcitx5-gtk, fcitx5-qt | 한글 입력 | |
| cliphist, wl-clipboard, wtype, jq | 클립보드 기록, Quickshell 클립보드 창(바로 붙여넣기) | |
| grim, slurp | 스크린샷 (slurp는 화면 공유 모니터 선택에도) | |
| zsh, zsh-autosuggestions, zsh-syntax-highlighting, fzf | 기본 셸과 플러그인 (`stow/zsh`) | oh-my-zsh 안 씀 |
| gtklock, swayidle, wlopm | 잠금, 자동 잠금, 모니터 끄기 | |
| swaylock | 비상용 잠금 | |
| playerctl | 미디어 키 | |
| mate-polkit | 관리자 암호 창 | |
| xdg-desktop-portal-wlr | 화면 공유/스크린샷 portal (Mango 기본 portal 설정이 요구) | |
| plocate, python3, glib2 | 런처 파일 검색(fuzzel-spotlight 모듈) | Workstation 기본 |
| stow | dotfiles 링크 (`desktop-baseline/stow/`) | |
| snapper, libdnf5-plugin-actions | 시스템 스냅샷 (README 4.6) | |

```sh
sudo dnf install mangowm ghostty \
  quickshell fontawesome-7-free-fonts wlrctl ddcutil \
  fcitx5 fcitx5-hangul fcitx5-configtool fcitx5-gtk fcitx5-qt \
  cliphist wl-clipboard wtype jq \
  grim slurp gtklock swayidle wlopm swaylock playerctl \
  mate-polkit xdg-desktop-portal-wlr \
  plocate python3 glib2 \
  snapper libdnf5-plugin-actions stow
```

## 3. 애매한 것 (골라야 함)

| 패키지 | 지금 상태 | 판단할 것 |
|---|---|---|
| adw-gtk3-theme | 직접 설치 | GTK3 앱을 libadwaita 모양으로. 꾸미기 단계에서 결정 |
| xorg-x11-server-Xwayland | 의존성 | X11 앱(일부 게임 등)을 쓰려면 필요. Mango가 직접 요구하지는 않음 |
| nautilus | Workstation 기본 | 파일 관리자. 다른 걸 쓸지 |
| 설치 이미지 | Fedora Workstation(GNOME)에서 시작 | 새 설치도 Workstation으로 할지, 최소 설치에서 시작할지 |

## 4. 설치 후

- `~/.config/desktop-baseline`을 복원(git clone 등)
- 링크: `stow -d ~/.config/desktop-baseline/stow -t ~ $(ls ~/.config/desktop-baseline/stow)`
- Quickshell 서비스: `systemctl --user link ~/.config/quickshell/systemd/quickshell.service`
- fcitx5: fcitx5를 끈 상태에서 `snapshots/fcitx5/`를 `~/.config/fcitx5/`로 복사
- 모듈 설치: `~/.config/fuzzel-spotlight/install.sh`
- zsh: 기본 셸 `chsh -s /usr/bin/zsh`, Starship 바이너리(패키지 없음)는 `stow/starship/README.md`의 명령으로 `~/.local/bin`에
- snapper 설정: README 4.6 (`system/`의 파일 사용)
