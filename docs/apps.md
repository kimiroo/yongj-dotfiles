# 새 설치용 앱 목록 (초안) — 셸/WM 관련만

기준: 2026-12-06 시스템, 12-07 갱신(저장소가 부르는 명령 → `rpm -qf`로 패키지 대조). `dnf history`에서 직접 설치한 것 + 실제로 쓰는데 다른 패키지에 딸려 들어온 것.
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
# NVIDIA 드라이버: RPM Fusion nonfree (Workstation "타사 저장소"에 있는 rpmfusion-nonfree-nvidia-driver)
sudo dnf config-manager setopt rpmfusion-nonfree-nvidia-driver.enabled=1
```

## 2. 패키지 (12-07 기준: 저장소의 스크립트·설정이 실제로 부르는 것)

### Terra / COPR
| 패키지 | 용도 |
|---|---|
| mangowm | 컴포지터 + `mmsg` (scenefx는 Fedora 공식에서 의존성으로) |
| ghostty | 터미널 (COPR `scottames/ghostty`) |

### RPM Fusion (NVIDIA 있을 때만)
| 패키지 | 용도 |
|---|---|
| akmod-nvidia | 드라이버 (커널마다 빌드, 알림: `system/usr/local/libexec/akmods-notify`) |
| xorg-x11-drv-nvidia-cuda | CUDA + `nvidia-smi` + 바 GPU 값이 쓰는 NVML(`libnvidia-ml.so.1`, `-cuda-libs`) |

### Fedora 공식
| 패키지 | 용도 | 비고 |
|---|---|---|
| quickshell | 셸 UI: 바·팝업·런처·클립보드·알림·잠금 화면·그리터 화면 (`stow/quickshell`) | |
| greetd, greetd-selinux, cage | 로그인 화면(cage 안에서 Quickshell 그리터, `system/etc/greetd`) | selinux 없으면 greetd가 막힘 |
| systemd-boot-unsigned | 부트로더(GRUB 대신, `system/boot/efi/loader`) | |
| swaybg | 바탕화면 그림(`stow/wallpaper`) | |
| fontawesome-7-free-fonts | 바 아이콘 글꼴 | 글꼴 전체 목록(최소 설치·NixOS): `docs/fonts.md` 맨 위 |
| fcitx5, fcitx5-hangul, fcitx5-configtool, fcitx5-gtk, fcitx5-qt | 한글 입력 | |
| cliphist, wl-clipboard, wtype, jq | 클립보드 기록·바로 붙여넣기 | |
| grim, slurp | 스크린샷, 화면 공유 모니터 선택 | |
| swayidle, wlopm | 자동 잠금, 모니터 끄기(바 디스플레이 팝업) | |
| kanshi, wlr-randr, xrandr, wdisplays | 모니터 배치 저장·복원(wdisplays로 끌어 놓고 `monitor-save`), XWayland 주 모니터(`stow/kanshi`) | |
| ddcutil | 모니터 밝기(DDC/CI) | 선택 |
| wlrctl | 로그인 때 마우스를 주 모니터 가운데로 | |
| playerctl | 미디어 키 | |
| mate-polkit | 관리자 암호 창 | |
| xdg-desktop-portal-wlr | 화면 공유/스크린샷 portal | |
| xorg-x11-server-Xwayland | X11 앱(Steam·Proton 게임·Wine 카카오톡) | 12-07 필수로 결정 |
| adw-gtk3-theme | GTK3 테마 "Baseline"의 바탕(`stow/gtk`가 import) | 12-07 필수로 결정 |
| python3-dbus, python3-gobject, python3-xlib | Wine 트레이 다리(`stow/wine-sni-bridge`) | |
| libnotify | `notify-send`(스크립트 알림) | Workstation 기본 |
| plocate, python3, glib2 | 런처 파일 검색(`stow/fuzzel-spotlight`) | Workstation 기본 |
| zsh, zsh-autosuggestions, zsh-syntax-highlighting, fzf, fastfetch | 셸(`stow/zsh`) | Starship은 패키지 없음 → 5번 |
| fd-find, zoxide, ffmpegthumbnailer | yazi 미리보기·검색 보조(`stow/yazi`) | yazi 자체는 패키지 없음 → 5번 |
| stow | dotfiles 링크 | |
| snapper, libdnf5-plugin-actions | 시스템 스냅샷 (README 4.6) | |

```sh
sudo dnf install mangowm ghostty akmod-nvidia xorg-x11-drv-nvidia-cuda \
  quickshell greetd greetd-selinux cage systemd-boot-unsigned swaybg fontawesome-7-free-fonts \
  fcitx5 fcitx5-hangul fcitx5-configtool fcitx5-gtk fcitx5-qt \
  cliphist wl-clipboard wtype jq grim slurp \
  swayidle wlopm kanshi wlr-randr xrandr wdisplays ddcutil wlrctl playerctl \
  mate-polkit xdg-desktop-portal-wlr xorg-x11-server-Xwayland adw-gtk3-theme \
  python3-dbus python3-gobject python3-xlib libnotify plocate python3 glib2 \
  zsh zsh-autosuggestions zsh-syntax-highlighting fzf fastfetch fd-find zoxide ffmpegthumbnailer \
  stow snapper libdnf5-plugin-actions
```

## 3. 애매한 것 (골라야 함)

| 패키지 | 지금 상태 | 판단할 것 |
|---|---|---|
| 설치 이미지 | Fedora Workstation(GNOME)에서 시작 | 새 설치는 **최소 설치 또는 NixOS** 예정(12-07). 최소 설치면 이 목록의 "Workstation 기본" 표시된 것도 직접 설치 |

정한 것(12-07): 파일 관리자 = yazi(`stow/yazi`, nautilus 대신 — 지우기: `sudo dnf remove nautilus`).
휴대폰·공유 폴더: `gvfs gvfs-mtp gvfs-smb`(yazi에서 `gio mount`로 연결한 폴더를 엶), SMB를 시스템에 붙일 때는 `cifs-utils`, `smbclient` 명령은 `samba-client`.

지운 것(12-07): swaylock·gtklock(잠금은 Quickshell만, 죽으면 `scripts/lock`이 재시작), gtkgreet(그리터가 Quickshell로 바뀜). 안 쓰는 설정 파일도 저장소에서 지움(git 기록에 남음).

## 4. 셸/WM 밖의 앱 (12-07, `dnf history`에서)

| 앱 | 어디서 | 비고 |
|---|---|---|
| firefox | Fedora (Workstation 기본) | |
| intel-media-driver | RPM Fusion nonfree (이것만, 아래) | Intel GPU 기계: AV1 등 영상 하드웨어 디코딩 |
| google-chrome-stable | google-chrome 저장소(Workstation "타사 저장소") | |
| steam | RPM Fusion nonfree steam (같은 "타사 저장소") | |
| Bottles (`com.usebottles.bottles`) | Flathub | 카카오톡 등 Wine 앱 |
| neovim, gh, htop, btop | Fedora | |
| android-tools | Fedora | adb·fastboot(Android platform-tools)만 필요할 때 |
| gvfs, gvfs-mtp, gvfs-smb, cifs-utils, samba-client | Fedora (Workstation 기본) | 휴대폰(MTP)·SMB 공유 폴더 (`stow/yazi` README) |
| podman, toolbox | Fedora (Workstation 기본) | |

```sh
sudo dnf config-manager setopt google-chrome.enabled=1 rpmfusion-nonfree-steam.enabled=1
sudo dnf install google-chrome-stable steam neovim gh htop btop android-tools gvfs gvfs-mtp gvfs-smb cifs-utils samba-client
flatpak install flathub com.usebottles.bottles
```

`python3-devel gcc-c++ cmake`는 12-06 기기 개조 작업용으로 잠깐 설치한 것 — 목록에서 뺌.

### Intel 영상 하드웨어 디코딩: RPM Fusion `intel-media-driver` (12-08)
Fedora판 `libva-intel-media-driver`는 VP9은 GPU로 풀지만 **AV1은 못 풂**(ffmpeg 시험:
`No support for codec av1 profile 0`) → 유튜브(AV1)가 CPU 디코딩(Firefox RDD 프로세스 CPU 50%, 노트북 배터리 약 +6W).
RPM Fusion 전체판은 `/usr/lib64/dri-nonfree/`에 설치되고 libva가 그쪽을 먼저 읽음(Fedora판과 같이 깔려도 됨).
저장소는 이 패키지만 받도록 좁힘(free는 꺼 둠, nonfree는 `includepkgs`):

```sh
sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
                 https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
sudo dnf config-manager setopt rpmfusion-free.enabled=0 rpmfusion-free-updates.enabled=0 \
     rpmfusion-nonfree.includepkgs=intel-media-driver rpmfusion-nonfree-updates.includepkgs=intel-media-driver
sudo dnf install intel-media-driver
```

확인: `ffmpeg -hwaccel vaapi -i <AV1 파일> -f null -`가 오류 없이 돌고, 유튜브 "전문가용 통계"가 `av01`인데
Firefox RDD 프로세스 CPU가 몇 %대. NVIDIA만 있는 데스크톱엔 필요 없음.

### Steam 게임: 포커스를 잃으면 다시 로딩하는 게임 (블루 아카이브, 12-07)
Wine 가상 데스크톱으로 해결(한글 입력 유지): `~/.config/wine-vdesktop/wine-vdesktop`에서 게임을 골라 켬.
자세한 이유와 손으로 하는 법: `stow/wine-vdesktop/.config/wine-vdesktop/README.md`.

## 5. 설치 후

전체 순서(Workstation에서 시작, 컴퓨터마다 다른 파일 주의): [new-machine.md](new-machine.md)

- `git clone https://github.com/kimiroo/yongj-dotfiles ~/.config/desktop-baseline`
- 링크: `stow -d ~/.config/desktop-baseline/stow -t ~ $(ls ~/.config/desktop-baseline/stow)`
- 시스템 파일(`system/`): 각 폴더 README의 `sudo install` 명령 — greetd(그리터), dracut·GRUB(부팅 화면),
  fstab + 스왑파일(Hibernate, `stow/power/.config/power/README.md`), snapper(README 4.6), akmods 알림
- Quickshell 서비스: `systemctl --user link ~/.config/quickshell/systemd/quickshell.service`
- fcitx5: fcitx5를 끈 상태에서 `snapshots/fcitx5/`를 `~/.config/fcitx5/`로 복사
- 모듈 설치: `~/.config/fuzzel-spotlight/install.sh`, `systemctl --user link`로 wine-sni-bridge(그 README)
- 모니터: 새 컴퓨터에선 배치 다시 저장(`~/.config/kanshi/monitor-save`), 주 모니터 `monitor-system`
- zsh: 기본 셸 `chsh -s /usr/bin/zsh`, Starship·yazi 바이너리는 각 README(`stow/starship`, `stow/yazi`)의 명령으로 `~/.local/bin`에
