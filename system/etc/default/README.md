# 부팅 화면 (GRUB 해상도, initramfs 크기)

- `grub` (`/etc/default/grub`): 원본은 git 기록(첫 커밋). 바꾼 것
  - `GRUB_TERMINAL_OUTPUT="gfxterm"` + `GRUB_GFXMODE=auto`: 그래픽카드 EFI 롬이 주는 가장 좋은 모드(보통 네이티브)로 GRUB
    (윈도우 `bcdedit /set highestmode on`과 같은 것). 원래 `console`(글자 모드, 낮은 해상도)
  - `GRUB_GFXPAYLOAD_LINUX=keep`: 그 해상도를 리눅스에 넘김 → 디스크 암호(LUKS) 화면·부팅 로고(plymouth bgrt)도 선명
- `../dracut.conf.d/90-desktop-baseline.conf`: initramfs에서 nouveau·nova_core 빼기. 커널 명령줄에서 막아 둔 드라이버인데
  dracut이 이들과 GSP 펌웨어(~100MB)를 넣어서 initramfs가 176MB였음. GRUB은 이걸 읽는 동안 화면에 아무것도 못 그림
  (검은 화면) → 작게 만들어 그 시간을 줄임. NVIDIA 드라이버는 원래 initramfs에 없음(akmod-nvidia 설정), 루트 디스크에서 로드
- 메뉴 숨기기(선택): `grub2-editenv - set menu_auto_hide=1` → 메뉴는 Shift/Esc/F8을 누를 때와 지난 부팅이 실패했을 때만.
  매번 5초 기다림이 없어짐

## 적용 (저장소 폴더에서, sudo)

```sh
cd ~/.config/desktop-baseline
sudo install -m 644 system/etc/default/grub /etc/default/grub
sudo install -m 644 system/etc/dracut.conf.d/90-desktop-baseline.conf /etc/dracut.conf.d/
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
sudo dracut -f --regenerate-all          # 설치된 커널 전부의 initramfs 다시 만들기(1~2분)
ls -la /boot/initramfs-*                 # 크기 확인
sudo grub2-editenv - set menu_auto_hide=1   # (선택) 메뉴 숨기기
```

## 되돌리기

GRUB 화면이 이상하면(글자가 안 보이는 등) 메뉴에서 그냥 Enter로 부팅한 뒤:

```sh
git -C ~/.config/desktop-baseline show 14205fc:system/etc/default/grub | sudo tee /etc/default/grub
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
sudo rm /etc/dracut.conf.d/90-desktop-baseline.conf && sudo dracut -f --regenerate-all
sudo grub2-editenv - unset menu_auto_hide
```
