# 로그인 화면: GDM → greetd + Quickshell 그리터 (cage 안)

- `quickshell/shell.qml`: 로그인 화면. 처음엔 배경화면 + 시계·날짜만(윈도우처럼), 클릭하거나 키를 누르면 어두워지며
  사용자 이름·비밀번호 칸이 나타남(첫 글자도 칸에 들어감). Esc 또는 30초 입력 없으면 다시 처음 화면. 오른쪽 아래 다시 시작·끄기.
  Quickshell의 `Quickshell.Services.Greetd`로 greetd와 직접 대화. 홈을 못 읽으니 색·글꼴은 `Theme.qml`에서 복사.
  모니터가 여럿이면(cage는 창 하나를 전체에 띄움) 배경·시계는 모든 모니터에(GNOME처럼), 이름·비밀번호 칸·전원 버튼은
  마우스 포인터가 있는 모니터로 따라감. 포인터가 움직이기 전엔 주 모니터. 주 모니터 순서: `/etc/greetd/primary`(지정) → 노트북 내장 화면(eDP·LVDS·DSI) → 가장 큰 모니터
- `../../usr/local/bin/greeter`: cage 안에서 실행. ① `/etc/greetd/kanshi.conf`로 kanshi 실행(로그인 화면도 데스크톱과
  같은 모니터 배치, cage가 출력 설정을 받음) ② `/etc/greetd/primary`("제조사 모델 일련번호")를 포트 이름으로 바꿔
  `GREETER_PRIMARY`로 넘김 ③ `qs -p /etc/greetd/quickshell`. 미리보기는 `GREETER_ETC=<폴더>`로 다른 폴더를 읽게 함
- 마우스: 로그인 화면이 뜬 직후 kanshi가 모드를 바꾸며(LG 60→165Hz) 모니터를 다시 켜는 동안 포인터가 다른 모니터로
  밀려나 그대로 있었음 → `greeter`가 배치가 자리 잡은 뒤(wlr-randr가 0.6초 그대로, 최대 6초) 주 모니터 가운데로 옮김.
  `wlrctl`(가상 포인터, cage가 지원, fedora 패키지) 필요 — 없으면 이 단계만 건너뜀
- 데스크톱 모니터 설정을 로그인 화면에 복사: wdisplays로 배치 → `monitor-save` → `~/.config/kanshi/monitor-system [주 모니터 포트]`
  → 출력된 sudo 명령 실행(`kanshi.conf`, `primary`를 `/etc/greetd`로). 자세한 건 `stow/kanshi/README.md`
  사용자가 여럿이면 이름을 눌러 바꿈. 미리보기: `cage` 헤드리스로 띄우고 `grim`으로 캡처(아래)
- 처음엔 gtkgreet였는데 꾸밀 수 있는 범위가 좁아 바꿈(`gtkgreet.css`·`environments`는 되돌리기용으로 남김). gtkgreet 패키지는 12-07 지움 → 되돌리려면 `sudo dnf install gtkgreet` 먼저

- `config.toml`: 로그인 화면 = `cage -s -- /usr/local/bin/greeter` (사용자 `greetd`). 원래 내용은 git 기록
- 로그는 화면 대신 저널로(`systemd-cat`): 로그인 화면 전·Mango 첫 화면 전에 콘솔 글자가 번쩍이던 것. 보기: `journalctl -b -t greeter`, `journalctl -b -t mango`
- 로그인 중: 화살표 자리에 도는 스피너 + "Signing in…", 세션이 시작되면 그리터는 바로 종료(`Qt.quit()`).
  greetd는 그리터가 끝나야 세션을 시작함(최대 5초 기다린 뒤 강제 종료). `greeter`가 `exec qs`였을 때는 뒤에 띄운
  kanshi가 cage를 붙잡아 그리터가 안 끝나서 로그인마다 5초씩 멈춰 있었음 → qs가 끝나면 kanshi를 끄고 종료
- 비밀번호가 틀리면 greetd가 세션을 스스로 끝냄 → 그리터가 다시 취소하지 않음(했더니 "Connection refused"가 "Wrong password"를 덮었음)
- `environments`: gtkgreet 세션 목록 = `/usr/local/bin/mango-session`
- `../../usr/local/bin/mango-session`: GDM이 넣어 주던 `XDG_SESSION_TYPE=wayland`·`XDG_CURRENT_DESKTOP=mango`·
  `XDG_SESSION_DESKTOP=mango`를 넣고 `mango` 실행(포털·Quickshell 등 사용자 서비스가 이 값을 씀)
- `gtkgreet.css`: 테마 색(홈을 못 읽어서 값 복사) + 배경 `/etc/greetd/background.png`(= `wallpaper set`이 알려 주는 sudo 명령으로 복사)
- 왜 greetd: GDM은 GNOME 쪽(무겁고 꾸미기 어려움). gtkgreet는 gtklock(잠금 화면)과 같은 GTK 바탕이라 모양을 맞추기 쉬움

## 설치 (저장소 폴더에서, sudo)

```sh
cd ~/.config/desktop-baseline
sudo install -m 644 system/etc/greetd/config.toml system/etc/greetd/environments system/etc/greetd/gtkgreet.css /etc/greetd/
sudo install -D -m 644 system/etc/greetd/quickshell/shell.qml /etc/greetd/quickshell/shell.qml
sudo install -m 755 system/usr/local/bin/mango-session system/usr/local/bin/greeter /usr/local/bin/
sudo install -m 644 ~/.config/kanshi/config /etc/greetd/kanshi.conf      # 모니터 배치 (monitor-system이 알려 주는 것과 같음)
sudo install -m 644 ~/.config/kanshi/primary /etc/greetd/primary
sudo install -m 644 ~/.local/share/wallpaper/current.png /etc/greetd/background.png
sudo systemctl disable gdm
sudo systemctl enable greetd
# 다시 시작하면 적용
```

## 미리보기 (greetd 없이, 화면에 창을 띄우지 않음)

```sh
R=$(mktemp -d); env -u WAYLAND_DISPLAY XDG_RUNTIME_DIR=$R WLR_BACKENDS=headless WLR_RENDERER=pixman \
  WLR_LIBINPUT_NO_DEVICES=1 QT_WAYLAND_DISABLE_WINDOWDECORATION=1 timeout 10 cage -- qs -p system/etc/greetd/quickshell &   # 앞에 GREETER_PREVIEW_ACTIVE=1 = 입력 화면, GREETER_MONO=1 = 고정폭 시계·이름
sleep 6; WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=$R grim preview.png
```

## 되돌리기 (로그인 화면이 안 뜨면)

Ctrl+Alt+F2 → 글자 로그인 → 아래 실행 → 다시 시작. (cage `-s` = VT 전환 허용)

```sh
sudo systemctl disable greetd
sudo systemctl enable gdm
sudo reboot
```
