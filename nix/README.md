# NixOS (초안, 12-08)

Fedora에서 만든 이 데스크톱을 NixOS로 옮기기 위한 flake. **아직 실제 기계에 설치해 본 적 없음**:
두 호스트(desktop, laptop) 설정이 끝까지 평가되는 것, home-manager 링크 파일이 만들어지는 것,
직접 정의한 글꼴 2개가 받아져 Fedora와 같은 파일(SHA-256)이 되는 것까지만 확인함(컨테이너 안 `nix`, 12-08).

## 구조

| 파일 | 내용 | Fedora에서는 |
|---|---|---|
| `../flake.nix` | 입력(nixos-unstable, home-manager, Mango flake 0.19.12), 호스트 2개, 사용자 이름 | — |
| `../flake.lock` | 위 입력의 고정 버전 (`nix flake update`로 올림) | — |
| `modules/system.nix` | 부팅(systemd-boot·plymouth), greetd + Quickshell 그리터, fcitx5, 서비스, 글꼴, 프로그램 | `system/`, `docs/apps.md`, `docs/fonts.md` |
| `hosts/desktop` | NVIDIA(open 모듈) + **VA-API 영상 디코딩**(nvidia-vaapi-driver) | RPM Fusion akmod (디코딩은 안 해 둠) |
| `hosts/laptop` | i915 OLED 밝기, Arc dGPU 절전 udev, intel-media-driver | `docs/new-machine.md`, `system/etc/udev` |
| `hosts/stand-in.nix` | 설치 전 평가용 가짜 디스크 (부팅 불가) | — |
| `home/` | home-manager: `stow/`를 링크 | `stow -d stow -t ~ ...` |

**설정 파일은 Nix로 옮기지 않음.** `stow/` 그대로 두고 home-manager가 저장소 파일을 직접 가리키는 링크를
만듦(`mkOutOfStoreSymlink`) → 저장소에서 고치면 바로 반영, 다시 빌드는 새 파일·폴더 자리가 생길 때만.
어떤 단위로 링크하는지는 stow와 같음(`home/default.nix` 맨 위 설명). 저장소 위치는 `desktopBaseline.repoPath`
(기본 `~/.config/desktop-baseline`).

## 설치 (한 기계)

1. NixOS 설치 이미지(최소)로 부팅, 디스크 나누기 — `docs/new-machine.md` "파티션"과 같되 **EFI 2 GiB를 `/boot`에**
   (별도 ext4 `/boot` 없음: systemd-boot가 커널을 EFI 파티션에서 바로 읽음). 나머지 LUKS2 → btrfs, 서브볼륨
   `root` `home` `log` `cache` (+ 나중에 `snapshots`, Hibernate면 `swap`).
2. `nixos-generate-config --root /mnt` → 생긴 `/mnt/etc/nixos/hardware-configuration.nix`를
   이 저장소의 `nix/hosts/<desktop|laptop>/hardware-configuration.nix`로 복사(커밋 대상).
3. 저장소를 `/mnt/home/<사용자>/.config/desktop-baseline`에 받고, 그 안에서
   `nixos-install --flake .#<desktop|laptop>` → 사용자 비밀번호 `nixos-enter --root /mnt -c 'passwd <사용자>'`.
4. 재부팅 → 그리터 → Mango. 그 뒤 바꿀 때: `sudo nixos-rebuild switch --flake ~/.config/desktop-baseline#<호스트>`.
5. 손으로 하는 것(Fedora와 같음): `wallpaper set <이미지>`, 그리터용 `/etc/greetd/{kanshi.conf,primary,background.png}`
   (`monitor-system`·`wallpaper set`이 명령을 알려 줌), 첫 파일 색인 `~/.config/fuzzel-spotlight/spotlight --update all`.

`stateVersion`(modules/system.nix)은 설치한 릴리스로 바꾸고 그 뒤로는 그대로 둘 것.

## 실제 기계에서 확인할 것 (평가만으로는 모름)

- [ ] 그리터: `greeter` 사용자가 `/etc/greetd/kanshi.conf` 등을 읽는지, 로그인 → `mango-session`이 뜨는지
- [ ] 사용자 서비스(Quickshell, bt-agent, wine-sni-bridge)의 PATH에 `qs`·`python3`가 있는지 (`systemctl --user show-environment`)
- [ ] 파이썬 스크립트의 `gi`가 Gio를 찾는지(`GI_TYPELIB_PATH`): bt-agent 로그 "registered as default agent"
- [ ] polkit 암호 창(`mango/scripts/polkit-agent`가 `/run/current-system/sw/libexec`에서 찾음)
- [ ] fcitx5 한글 입력(Mango `exec_once`로 시작 + `i18n.inputMethod`)
- [ ] GTK 테마 Baseline이 adw-gtk3을 읽는지(`~/.local/share/themes/adw-gtk3` → Nix 저장소 링크)
- [ ] 글꼴: `docs/fonts.md`의 `fc-match` 확인 명령
- [ ] desktop: `vainfo`에 NVIDIA 드라이버, 유튜브 `av01` 재생 때 Firefox CPU 낮음
- [ ] laptop: OLED 밝기 키, 배터리 소비(Arc 절전), 전원 프로필(power-profiles-daemon)
- [ ] Hibernate: `swapDevices` + `boot.resumeDevice`는 아직 없음(스왑파일 만든 뒤 추가)

## 평가해 보기 (Nix 없는 Fedora에서)

```sh
podman run --rm -v ~/.config/desktop-baseline:/src:ro --security-opt label=disable docker.io/nixos/nix sh -c '
  cp -r /src /repo && cd /repo && nix --extra-experimental-features "nix-command flakes" \
  eval --raw .#nixosConfigurations.desktop.config.system.build.toplevel.drvPath'
```
(`--security-opt label=disable`: `:Z`를 쓰면 저장소 파일의 SELinux 레이블이 바뀜 — 12-08 한 번 그래서
`restorecon -RF ~/.config/desktop-baseline`으로 되돌림.)
