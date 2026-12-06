# 새 설치용 앱 목록 (초안) — 셸/WM 관련만

기준: 2026-12-06 시스템. `dnf history`에서 직접 설치한 것 + 실제로 쓰는데 다른 패키지에 딸려 들어온 것.
DMS, niri, 실험하다 지운 것(rofi, Vicinae)은 뺐다. 브라우저/게임/개발 도구 등 셸·WM과 무관한 앱은 아직 다루지 않음.

> **주의**: `waybar`, `fuzzel`, `swaylock`, `playerctl`, `fontawesome-7-free-fonts`, `wl-clipboard`, `jq`는 지금
> 시스템에서 **niri의 의존성으로** 들어와 있다. 새 설치에서는 반드시 직접 적어야 하고, 지금 시스템에서는
> `sudo dnf mark user ...`로 표시해 두면 niri를 지워도 남는다.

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
| waybar | 바 | 지금은 niri 의존성 |
| fontawesome-7-free-fonts | Waybar 아이콘 글꼴 | 지금은 niri 의존성 |
| fuzzel | 런처, 클립보드 목록 | 지금은 niri 의존성 |
| fcitx5, fcitx5-hangul, fcitx5-configtool, fcitx5-gtk, fcitx5-qt | 한글 입력 | |
| SwayNotificationCenter | 알림 + 기록 패널 | |
| cliphist, wl-clipboard, wtype, jq | 클립보드 기록, cliphist-paste 모듈 | wl-clipboard·jq는 지금 의존성 |
| grim, slurp | 스크린샷 (slurp는 화면 공유 모니터 선택에도) | |
| gtklock, swayidle, wlopm | 잠금, 자동 잠금, 모니터 끄기 | |
| swaylock | 비상용 잠금 | 지금은 niri 의존성 |
| playerctl | 미디어 키 | 지금은 niri 의존성 |
| mate-polkit | 관리자 암호 창 | |
| xdg-desktop-portal-wlr | 화면 공유/스크린샷 portal (Mango 기본 portal 설정이 요구) | |
| plocate, python3, glib2, xdg-utils | fuzzel-spotlight 모듈 | Workstation 기본 |
| snapper, libdnf5-plugin-actions | 시스템 스냅샷 (README 4.6) | 설정 진행 중 |

```sh
sudo dnf install mangowm ghostty \
  waybar fontawesome-7-free-fonts fuzzel \
  fcitx5 fcitx5-hangul fcitx5-configtool fcitx5-gtk fcitx5-qt \
  SwayNotificationCenter cliphist wl-clipboard wtype jq \
  grim slurp gtklock swayidle wlopm swaylock playerctl \
  mate-polkit xdg-desktop-portal-wlr \
  plocate python3 glib2 xdg-utils \
  snapper libdnf5-plugin-actions
```

## 3. 애매한 것 (골라야 함)

| 패키지 | 지금 상태 | 판단할 것 |
|---|---|---|
| quickshell | DMS 쪽 COPR에서 들어옴, 업데이트 끊김. 직접 설치 표시 | 나중에 쓸지. 쓴다면 출처(Fedora 공식은 0.2.1 스냅숏) |
| adw-gtk3-theme | 직접 설치 | GTK3 앱을 libadwaita 모양으로. 꾸미기 단계에서 결정 |
| xorg-x11-server-Xwayland | 의존성 | X11 앱(일부 게임 등)을 쓰려면 필요. Mango가 직접 요구하지는 않음 |
| alacritty, xwayland-satellite | niri와 함께 들어옴 | niri 전용이라 빼도 됨 |
| nautilus | Workstation 기본 | 파일 관리자. 다른 걸 쓸지 |
| 설치 이미지 | Fedora Workstation(GNOME)에서 시작 | 새 설치도 Workstation으로 할지, 최소 설치에서 시작할지 |

## 4. 설치 후

- `~/.config/desktop-baseline`을 복원하고 모듈 링크: `ln -s desktop-baseline/modules/<이름> ~/.config/<이름>`
- 설정 파일을 `snapshots/`에서 제자리로 복사(mango, waybar, swayidle, fuzzel, fcitx5)
- 모듈 설치: `~/.config/fuzzel-spotlight/install.sh`
- snapper 설정: README 4.6
