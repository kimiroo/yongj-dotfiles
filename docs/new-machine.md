# 새 컴퓨터에 설치 (Fedora Workstation에서 시작, 12-07)

노트북 같은 두 번째 컴퓨터를 이 저장소대로 만드는 순서. 최소 설치용 스크립트는 아직 없어서
**Fedora 45 Workstation(GNOME)** 을 깔고 그 위에 올린다. GNOME은 지우지 않아도 됨(로그인 화면만 바뀜).
문제가 생기면 GNOME으로 로그인하면 되니 안전망 역할.

명령은 모두 일반 사용자로, `sudo`가 붙은 것만 관리자 권한. 경로는 `$HOME` 기준이라 사용자 이름이 달라도 됨.

## 0. 이 컴퓨터 전용이라 그대로 가져가면 안 되는 것

| 파일 | 왜 |
|---|---|
| `system/etc/fstab`, `system/etc/kernel/cmdline`, `system/etc/default/grub` | 데스크톱 디스크 UUID·LUKS UUID·NVIDIA(nouveau 차단) 값. 노트북에 넣으면 **부팅 안 됨**. 노트북은 설치 때 만들어진 걸 그대로 씀 |
| `system/etc/dracut.conf.d/90-desktop-baseline.conf` | NVIDIA 기준 + Hibernate용. Hibernate를 노트북에서도 할 때만(7번) |
| `system/boot/efi/loader/` (systemd-boot) | 선택. 처음엔 GRUB 그대로 두는 게 안전 |
| `stow/kanshi/.config/kanshi/primary` | 데스크톱 주 모니터 이름(LG). 노트북에서 `monitor-system`을 돌리면 이 파일이 바뀜 → 6번 주의 |

## 1. Fedora 설치

- Fedora 45 Workstation 설치. 디스크는 아래 "파티션"대로(데스크톱과 같은 모양).

### 파티션 (설치 화면: 저장소 → 직접 설정(Advanced/Custom), GPT)

| 파티션 | 크기 | 형식 | 마운트 | 왜 |
|---|---|---|---|---|
| EFI | **2 GiB** | FAT32 (EFI System) | `/boot/efi` | systemd-boot로 바꾸면 커널·initramfs가 여기 들어감. 데스크톱은 954 MiB에 커널 3개로 절반(469 MB) 사용 → 노트북은 넉넉히 |
| boot | 2 GiB | ext4 | `/boot` | Fedora 기본, GRUB용(systemd-boot로 바꾼 뒤엔 비상용 옛 커널) |
| 나머지 전부 | 남은 공간 | **LUKS2 암호화** → btrfs | (아래 서브볼륨) | 노트북은 잃어버릴 수 있으니 암호화 권장. 깨어날 때·켤 때 디스크 암호를 물음 |

btrfs 서브볼륨(설치 화면에서 "+"로, 이름은 데스크톱 문서와 같게):

| 서브볼륨 이름 | 마운트 | 언제 |
|---|---|---|
| `root` | `/` | 설치 때 |
| `home` | `/home` | 설치 때 |
| `log` | `/var/log` | 설치 때 (스냅샷 되돌려도 로그는 그대로) |
| `cache` | `/var/cache` | 설치 때 (스냅샷에 안 들어가게) |
| `snapshots` | `/.snapshots` | **나중에** — snapper가 자기 폴더를 만들려 해서 README 4.6 순서대로 |
| `swap` | `/swap` | **나중에, Hibernate를 쓸 때만** — 7번(스왑파일 크기 = RAM 이상) |

- 스왑 파티션은 만들지 않음: 평소엔 Fedora 기본 zram(메모리 압축), Hibernate용 디스크 스왑은 btrfs 스왑파일로.
- 압축(`compress=zstd:1`)은 Fedora가 알아서 붙임.
- 윈도우와 같이 쓰는 디스크라면: 기존 EFI 파티션을 `/boot/efi`로 재사용(포맷 안 함 체크 해제 주의)하고 나머지만 위처럼.

### 설치 직후
- 호스트 이름: `sudo hostnamectl hostname <이름>` (fastfetch·프롬프트에 나옴)
- 업데이트 후 재부팅: `sudo dnf upgrade --refresh && sudo reboot`

## 2. 저장소와 패키지

[docs/apps.md](apps.md) 1·2·4번 그대로. 다른 점:
- **NVIDIA 그래픽이 없으면**: 1번의 `rpmfusion-nonfree-nvidia-driver` 줄과 2번 명령의 `akmod-nvidia xorg-x11-drv-nvidia-cuda`를 뺌.
  (있으면 그대로. 설치 후 `modinfo -F version nvidia`가 나올 때까지 몇 분 기다렸다 재부팅.)
- 4번(Chrome·Steam 등)은 필요한 것만.

## 3. 글꼴

[docs/fonts.md](fonts.md) 맨 위 표. Workstation이면 Noto·Liberation 등은 이미 있음 → 직접 넣을 두 개만:

```sh
# 데스크톱에서 복사해 오는 게 제일 쉬움 (ssh가 되면)
scp <데스크톱>:/usr/local/share/fonts/{PretendardJPVariable,CodexMono-EA-Nerd}.ttf /tmp/
sudo install -m 644 /tmp/PretendardJPVariable.ttf /tmp/CodexMono-EA-Nerd.ttf /usr/local/share/fonts/
fc-cache -f
fc-match sans-serif; fc-match monospace     # 6번 stow 뒤: Pretendard JP Variable / CodexMono EA Nerd
```
(출처에서 받기: fonts.md "직접 설치한 글꼴" 표의 링크, SHA-256도 거기.)

## 4. 저장소 받기

```sh
git clone https://github.com/kimiroo/yongj-dotfiles ~/.config/desktop-baseline
```

## 5. 패키지가 없는 프로그램 (`~/.local/bin`)

- Starship: [stow/starship/README.md](../stow/starship/README.md)의 설치 명령
- yazi: [stow/yazi/README.md](../stow/yazi/README.md)의 설치 명령

## 6. 설정 링크 (stow)

```sh
B=~/.config/desktop-baseline/stow
stow -n -v -d $B -t ~ $(ls $B)        # 미리 보기: "existing target" 충돌이 있으면 그 파일을 먼저 치움
stow -d $B -t ~ $(ls $B)
```
- 충돌이 흔한 것: Workstation이 만든 `~/.zshrc`(없을 수도), `~/.config/gtk-3.0/`·`gtk-4.0/`의 파일,
  `~/.config/fontconfig/`. 안에 쓸 게 없으면 지우고 다시.
- 셸: `chsh -s /usr/bin/zsh`
- fcitx5: fcitx5를 끈 상태(`pkill fcitx5`)에서 `cp -r ~/.config/desktop-baseline/snapshots/fcitx5/. ~/.config/fcitx5/`
- 사용자 서비스:
  ```sh
  systemctl --user link ~/.config/quickshell/systemd/quickshell.service
  ~/.config/fuzzel-spotlight/install.sh
  systemctl --user enable --now ~/.config/quickshell/systemd/bt-agent.service   # 블루투스 페어링 에이전트(없으면 바 메뉴에서 페어링 안 됨)
  ```
  wine-sni-bridge(카카오톡 등 Wine 트레이)는 쓸 때만: [그 README](../stow/wine-sni-bridge/.config/wine-sni-bridge/README.md)
- 배경화면: `~/.config/wallpaper/wallpaper set <이미지>`

**모니터(kanshi)**: 데스크톱 프로필(`desk`)은 노트북 화면과 안 맞아서 그냥 무시됨 — 처음엔 노트북 화면만 기본값으로 뜸.
외부 모니터를 붙여 배치를 바꿨으면 `monitor-save`로 새 프로필을 **같은 파일에 추가**(데스크톱 것과 같이 있어도 됨, kanshi가
맞는 것만 씀). `monitor-system`(주 모니터 지정)은 `primary` 파일을 덮어써서 데스크톱과 git 충돌이 남 → 노트북에선
커밋하지 말 것(`git checkout stow/kanshi/.config/kanshi/primary`), 필요하면 그때 컴퓨터별로 나누기.

## 7. 시스템 파일 (`system/`, 각 README의 `sudo install`)

`cd ~/.config/desktop-baseline` 에서(README의 `system/...` 경로가 여기 기준). 필요한 것만, 이 순서로:
1. **로그인 화면(greetd)** — [system/etc/greetd/README.md](../system/etc/greetd/README.md). `mango-session`·`greeter`도 같이 설치.
   여기서 `gdm`을 끄고 `greetd`를 켬. **재부팅 전에** 한 번 GNOME에서 Mango를 시험해 볼 것: GDM 로그인 화면 톱니바퀴 → Mango.
2. 파일 검색 색인 설정: `sudo install -m 644 system/etc/updatedb.conf /etc/`
3. 노트북 OLED 화면(갤럭시북 등, 12-08): 밝기 값은 바뀌는데 화면이 그대로면 패널이 PWM이 아니라 DisplayPort(DPCD)로
   밝기를 받는 것 → i915에 Intel DPCD 방식을 강제(`=1`은 안 되는 보고가 많음), 재부팅:
   `sudo grubby --update-kernel=ALL --args=i915.enable_dpcd_backlight=3`
   (되돌리기 `--remove-args=i915.enable_dpcd_backlight`. 데스크톱의 `system/etc/kernel/cmdline`은 건드리지 말 것 — 0번 표)
4. 노트북: 전원 버튼 = 절전 — [system/etc/systemd/README.md](../system/etc/systemd/README.md);
   Intel 외장 GPU(Arc)가 있으면 자동 절전 — [system/etc/udev/README.md](../system/etc/udev/README.md)
5. 선택: snapper 스냅샷(README 4.6), akmods 알림(NVIDIA 있을 때), Hibernate(아래).

**Hibernate**: 노트북 RAM 크기 이상 스왑파일이 필요하고, fstab·UUID가 다르니 [stow/power/.config/power/README.md](../stow/power/.config/power/README.md)
"Hibernate"의 **명령을 노트북 값으로 바꿔서**(`UUID=` = `findmnt -no UUID /`, 크기 = RAM 이상) 실행.
`system/etc/fstab`을 복사하지 말고 마지막 두 줄만 노트북 `/etc/fstab`에 추가.

## 8. 첫 로그인

재부팅 → Quickshell 로그인 화면 → Mango. 확인:
- 바·배경·`Super+Enter`(Ghostty + fastfetch)·`Super+Space`(런처)·오른쪽 Alt 한/영
- `~/.config/power/power can Hibernate` 등 전원 메뉴 항목
- 문제가 있으면 다른 TTY(`Ctrl+Alt+F3`)에서 `sudo systemctl disable greetd && sudo systemctl enable gdm` 후 재부팅 → GNOME

## 9. 노트북에서 아직 안 되는 것 (데스크톱 기준으로 만들어서)

- ~~배터리~~: 12-08 바에 추가(잔량, 클릭 = 전원 프로필, 우클릭 = 다음 프로필).
- ~~화면 밝기~~: 12-08 노트북 화면(백라이트)도 바 디스플레이 팝업·휠·밝기 키로 조절(systemd-logind, sudo 불필요).
- 터치패드는 Mango 설정에 이미 있음(탭 클릭, 입력 중 끄기, 12-08부터 자연 스크롤·스크롤 속도 0.5배 `trackpad_scroll_factor` — 다시 로그인해야 적용).
- 덮개 닫기 = 절전(systemd 기본값)이고, 잠금 화면은 절전 전에 걸림(swayidle).
