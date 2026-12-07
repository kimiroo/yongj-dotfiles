# power — 잠금·로그아웃·절전·재부팅·종료

한 곳(`power` 스크립트)에서 처리하고, Quickshell 네 군데에서 부름. 목록(이름·아이콘·순서)은
`~/.config/quickshell/PowerActions.qml` 하나를 같이 씀(12-07, 전엔 런처용 .desktop 파일을 만들었음):
- 바 맨 오른쪽 전원 아이콘 → 팝업(Quickshell `popups/Power.qml`, 마우스 전용). 팝업을 여는 게 "정말?" 단계, 줄 한 번 클릭 = 실행.
- Super+Shift+Esc → 키보드 전원 메뉴(`popups/PowerMenu.qml`): ↑↓ + Enter 또는 글자 L E S H R P.
- 런처(Super+Space): `Lock`, `Log out`, `Suspend`, `Hibernate`, `Reboot`, `Power off`
  (shutdown/restart/sleep 등으로도 검색됨, 빈 칸일 땐 안 보임)
- 앱 메뉴(바 왼쪽 끝): 맨 아래 `Power` 하위 메뉴

## 되는 것만 보이기
로그인 때 Mango가 `power init`을 한 번 실행: logind에 Suspend/Hibernate/Reboot/PowerOff 가능 여부를 물어
`$XDG_RUNTIME_DIR/power-caps`에 저장. Quickshell(`PowerActions.qml`)이 이걸 읽어 네 곳 모두에서
안 되는 줄을 아예 뺌(파일이 바뀌면 바로 반영). 설정을 바꿨으면 `~/.config/power/power init` 다시 실행.
- 터미널: `~/.config/power/power lock|logout|suspend|hibernate|reboot|poweroff`

| 동작 | 명령 |
|---|---|
| lock | `~/.config/quickshell/scripts/lock` (Quickshell 잠금 화면, 응답 없으면 Quickshell 재시작 후 다시) |
| logout | `mmsg dispatch quit` (Mango 종료) |
| suspend / hibernate | `systemctl suspend` / `hibernate` (swayidle `before-sleep`가 먼저 잠금) |
| reboot / poweroff | `systemctl reboot` / `poweroff` |

## Hibernate
zram(메모리 안)만으로는 불가(logind `CanHibernate=na`) → 디스크 스왑파일 32G(RAM 31G 이상)를 따로 둠(12-07).
- 위치: btrfs 최상위 서브볼륨 `swap` → `/swap/swapfile`. home·log처럼 따로라 루트 스냅샷에 안 들어가고
  snapper 롤백해도 그대로. `btrfs filesystem mkswapfile`이 압축 끔(NOCOW)·미리 할당까지 해 줌.
- 우선순위 pri=10(zram은 100): 평소엔 zram 먼저, 디스크는 zram이 다 찼을 때와 hibernate 때만.
- SELinux: `/swap` 폴더와 파일 둘 다 `swapfile_t` 레이블(`semanage fcontext '/swap(/.*)?'`). 새 서브볼륨 폴더는 레이블이 없어(`unlabeled_t`) logind가 못 들어가 `CanHibernate`가 "Access denied"였음(12-07).
- 깨어날 위치: systemd(262)가 hibernate 때 EFI 변수 `HibernateLocation`에 적어 두고 initramfs가 읽음 →
  커널 인자 `resume=`/`resume_offset=` 필요 없음. initramfs에 dracut `resume` 모듈(`system/etc/dracut.conf.d/`).
- 디스크가 LUKS라 깨어날 때도 디스크 암호를 물음(정상).
- 파일: `system/etc/fstab`(마지막 두 줄), `system/etc/dracut.conf.d/90-desktop-baseline.conf`.
- 설치 명령(한 번):
  ```sh
  R=~/.config/desktop-baseline
  sudo mkdir -p /mnt/btrfs-top && sudo mount -o subvolid=5 UUID=ec656593-dca5-46e1-aaf0-cd36f535a36d /mnt/btrfs-top
  sudo btrfs subvolume create /mnt/btrfs-top/swap
  sudo umount /mnt/btrfs-top && sudo rmdir /mnt/btrfs-top
  sudo mkdir /swap
  sudo install -m 644 $R/system/etc/fstab /etc/fstab && sudo systemctl daemon-reload && sudo mount /swap
  sudo btrfs filesystem mkswapfile --size 32g --uuid clear /swap/swapfile
  sudo semanage fcontext -a -t swapfile_t '/swap(/.*)?' && sudo restorecon -Rv /swap
  sudo swapon -a
  sudo install -m 644 $R/system/etc/dracut.conf.d/90-desktop-baseline.conf /etc/dracut.conf.d/
  sudo dracut -f --regenerate-all
  ~/.config/power/power init
  ```
- 되돌리기: `sudo swapoff /swap/swapfile`, fstab 두 줄 지우기, `sudo umount /swap`, 최상위 마운트 후
  `btrfs subvolume delete <top>/swap`, dracut 줄 지우고 `sudo dracut -f --regenerate-all`.
