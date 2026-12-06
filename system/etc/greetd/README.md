# 로그인 화면: GDM → greetd + gtkgreet (cage 안)

- `config.toml`: 로그인 화면 = `cage -s -- gtkgreet -s /etc/greetd/gtkgreet.css` (사용자 `greetd`). 원래 내용은 git 기록
- `environments`: gtkgreet 세션 목록 = `/usr/local/bin/mango-session`
- `../../usr/local/bin/mango-session`: GDM이 넣어 주던 `XDG_SESSION_TYPE=wayland`·`XDG_CURRENT_DESKTOP=mango`·
  `XDG_SESSION_DESKTOP=mango`를 넣고 `mango` 실행(포털·Quickshell 등 사용자 서비스가 이 값을 씀)
- `gtkgreet.css`: 테마 색(홈을 못 읽어서 값 복사) + 배경 `/etc/greetd/background.png`(= `wallpaper set`이 알려 주는 sudo 명령으로 복사)
- 왜 greetd: GDM은 GNOME 쪽(무겁고 꾸미기 어려움). gtkgreet는 gtklock(잠금 화면)과 같은 GTK 바탕이라 모양을 맞추기 쉬움

## 설치 (저장소 폴더에서, sudo)

```sh
cd ~/.config/desktop-baseline
sudo install -m 644 system/etc/greetd/config.toml system/etc/greetd/environments system/etc/greetd/gtkgreet.css /etc/greetd/
sudo install -m 755 system/usr/local/bin/mango-session /usr/local/bin/
sudo install -m 644 ~/.local/share/wallpaper/current.png /etc/greetd/background.png
sudo systemctl disable gdm
sudo systemctl enable greetd
# 다시 시작하면 적용
```

## 되돌리기 (로그인 화면이 안 뜨면)

Ctrl+Alt+F2 → 글자 로그인 → 아래 실행 → 다시 시작. (cage `-s` = VT 전환 허용)

```sh
sudo systemctl disable greetd
sudo systemctl enable gdm
sudo reboot
```
