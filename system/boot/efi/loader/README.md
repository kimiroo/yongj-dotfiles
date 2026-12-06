# 부트로더: GRUB → systemd-boot (12-07)

왜: GRUB은 `gfxterm`·`GRUB_GFXMODE=auto`로도 낮은 해상도였고, Enter 후 커널+initramfs를 읽는 데(검은 화면) 십여 초.
systemd-boot는 펌웨어의 FAT 드라이버로 EFI 파티션에서 바로 읽고, `console-mode max`로 펌웨어 최고 해상도를 씀.

| 파일 | 어디로 | 내용 |
|---|---|---|
| `loader.conf` | `/boot/efi/loader/loader.conf` | 메뉴 1초(아무 키나 누르면 멈춤), `console-mode max`, 기본 = 최신 커널. 메뉴를 숨기면(`timeout 0`) 화면을 안 건드려서 `console-mode`가 적용 안 됨 → 낮은 해상도로 리눅스까지 감(확인함) |
| `../../../etc/kernel/cmdline` | `/etc/kernel/cmdline` | 커널 명령줄(GRUB 때 그대로: LUKS, nouveau·nova_core 차단, rhgb quiet) + `plymouth.use-simpledrm`. 바꾸면 `kernel-install add`로 다시 |
| `../../../etc/kernel/install.conf` | `/etc/kernel/install.conf` | `layout=bls`: 커널을 `/boot/efi/<machine-id>/<버전>/`에. 그러면 Fedora GRUB 플러그인은 알아서 빠짐 |

- 커널·NVIDIA 업데이트는 그대로 자동(kernel-install → dracut → 항목). akmods 훅도 그대로
- GRUB은 안 지움: 부팅 순서 2번째 "Fedora". 다만 새 커널은 GRUB 쪽(/boot)에 더는 안 들어감(옛 커널로만 부팅)

## 되돌리기
- 한 번만: BIOS 부팅 메뉴에서 "Fedora"
- 계속: `sudo efibootmgr -o <Fedora 번호>,...` (번호는 `efibootmgr`), `/etc/kernel/install.conf` 지우고
  `sudo kernel-install add <버전> /lib/modules/<버전>/vmlinuz`로 GRUB 쪽 항목을 다시 만듦

## 부팅 시간 (12-07 측정, 스톱워치 + `systemd-analyze`)

| 구간 | 전 | 원인 / 조치 |
|---|---|---|
| 부트로더 | GRUB 5.4~7.4초 | systemd-boot 0.78초 |
| 로고 꺼짐 → 디스크 암호 화면 | 13초 | plymouth가 LUKS면 진짜 그래픽 드라이버를 최대 8초 기다림(Fedora 기본 `DeviceTimeout=8`, `UseSimpledrmNoLuks=1`). NVIDIA는 initramfs에 없어 안 옴 → 꽉 8초 검은 화면. `plymouth.use-simpledrm`으로 바로 펌웨어 화면에 그림. 남는 것: 로고 뒤 펌웨어 ~4.6초(BIOS 설정) |
| 암호 → 로그인 화면(스피너) | 11초 | `NetworkManager-wait-online` 5.1초(NFS 쪽 서비스가 network-online을 걸어 둠, 쓰는 NFS 마운트 없음) → 끔. 나머지: 암호 풀기 2.4초, NVIDIA 로드 |

`timeout 0`(메뉴 숨김) vs `timeout 1`(메뉴 1초), 12-07 스톱워치:
- `timeout 0`: 로고 → 아주 잠깐(0.1~0.2초) 하얀 메뉴 깜박 → **13초 검은 화면** → 저해상도 암호 화면. 기록상 리눅스는
  커널 1.4초에 이미 암호를 묻고 있었음(그 뒤 아무 일 없음) → "준비됐는데 안 보이던" 시간. 원인은 확정 못 함(plymouth가
  화면 모드가 안 맞는 프레임버퍼에 그린 것으로 추정). 모니터 깜박임·신호 없음은 없었음
- `timeout 1`: 메뉴 1초(네이티브) → 바로 네이티브 암호 화면. 그래서 1초를 쓰고 이쪽으로. 더 파 보려면 `plymouth.debug`
