# 부트로더: GRUB → systemd-boot (12-07)

왜: GRUB은 `gfxterm`·`GRUB_GFXMODE=auto`로도 낮은 해상도였고, Enter 후 커널+initramfs를 읽는 데(검은 화면) 십여 초.
systemd-boot는 펌웨어의 FAT 드라이버로 EFI 파티션에서 바로 읽고, `console-mode max`로 펌웨어 최고 해상도를 씀.

| 파일 | 어디로 | 내용 |
|---|---|---|
| `loader.conf` | `/boot/efi/loader/loader.conf` | 메뉴 숨김(시작할 때 Space = 메뉴), `console-mode max`, 기본 = 최신 커널 |
| `../../../etc/kernel/cmdline` | `/etc/kernel/cmdline` | 커널 명령줄(GRUB 때 그대로: LUKS, nouveau·nova_core 차단, rhgb quiet). 바꾸면 `kernel-install add`로 다시 |
| `../../../etc/kernel/install.conf` | `/etc/kernel/install.conf` | `layout=bls`: 커널을 `/boot/efi/<machine-id>/<버전>/`에. 그러면 Fedora GRUB 플러그인은 알아서 빠짐 |

- 커널·NVIDIA 업데이트는 그대로 자동(kernel-install → dracut → 항목). akmods 훅도 그대로
- GRUB은 안 지움: 부팅 순서 2번째 "Fedora". 다만 새 커널은 GRUB 쪽(/boot)에 더는 안 들어감(옛 커널로만 부팅)

## 되돌리기
- 한 번만: BIOS 부팅 메뉴에서 "Fedora"
- 계속: `sudo efibootmgr -o <Fedora 번호>,...` (번호는 `efibootmgr`), `/etc/kernel/install.conf` 지우고
  `sudo kernel-install add <버전> /lib/modules/<버전>/vmlinuz`로 GRUB 쪽 항목을 다시 만듦
