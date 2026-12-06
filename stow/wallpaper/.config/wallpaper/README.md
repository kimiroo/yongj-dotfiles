# wallpaper — 배경화면 하나로 바탕화면·잠금 화면·로그인 화면

- `wallpaper set <이미지>`: 이미지를 PNG로 바꿔 `~/.local/share/wallpaper/current.png`에 두고 바로 바탕화면에 띄움.
  로그인 화면용으로 `/etc/greetd/background.png`에 복사하는 sudo 명령을 출력함(greetd는 다른 사용자로 돌아 홈을 못 읽음)
- 이미지는 저장소에 넣지 않음(용량). 저장소에는 이 스크립트만
- 바탕화면: `swaybg -m fill`(화면을 채우게 잘라서). Mango `exec_once=~/.config/wallpaper/wallpaper start`
- 잠금 화면: Quickshell `lock/Lock.qml`이 `~/.local/share/wallpaper/current.png`를 직접 읽음 (비상용 gtklock은 `-b`)
- 형식: ImageMagick(`magick`)이 읽는 것이면 됨. Fedora 기본 배경은 `.jxl`인데 swaybg·GTK가 못 읽어서 PNG로 바꿈
- 이미지가 없으면 테마 바탕색(`#14161a`)
- 12-07 임시: Fedora 45 기본 배경(밤) `/usr/share/backgrounds/f45/default/f45-01-night.jxl`. 마음에 드는 이미지로 바꾸기
