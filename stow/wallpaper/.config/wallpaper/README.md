# wallpaper — 배경화면 하나로 바탕화면·잠금 화면·로그인 화면

- `wallpaper set <이미지>`: 이미지를 PNG로 바꿔 `~/.local/share/wallpaper/current.png`에 두고 바로 바탕화면에 띄움.
  로그인 화면용으로 `/etc/greetd/background.png`에 복사하는 sudo 명령을 출력함(greetd는 다른 사용자로 돌아 홈을 못 읽음)
- 이미지는 저장소에 넣지 않음(용량). 예외: `blur-test.png`(아래, 21 KB)
- `blur-test.png`: 흐림·밝기 시험용 패턴(2560×1440, 세로 줄 16개 × 160px). 왼쪽부터 검정·하양·회색 50%·빨강·초록·파랑·
  노랑·청록·자홍, 그라데이션 검정→하양·하양→검정·무지개, 4px 검정/하양 가는 줄, 빨강→파랑, 터미널 배경 `#1a1a1a`·글씨 `#e5e5e5`.
  밝은 줄 위에서 상단바·터미널 글씨가 읽히는지, 가는 줄이 고르게 뭉개지는지 봄(12-07, 흐림 밝기 0.7 정할 때 씀).
  `wallpaper set ~/.config/wallpaper/blur-test.png` → 끝나면 원래 이미지로 다시 `set`
- 바탕화면: `swaybg -m fill`(화면을 채우게 잘라서). Mango `exec_once=~/.config/wallpaper/wallpaper start`
- 잠금 화면: Quickshell `lock/Lock.qml`이 `~/.local/share/wallpaper/current.png`를 직접 읽음
- 형식: ImageMagick(`magick`)이 읽는 것이면 됨. Fedora 기본 배경은 `.jxl`인데 swaybg·GTK가 못 읽어서 PNG로 바꿈
- 이미지가 없으면 테마 바탕색(`#14161a`)
- 12-07 임시: Fedora 45 기본 배경(밤) `/usr/share/backgrounds/f45/default/f45-01-night.jxl`. 마음에 드는 이미지로 바꾸기
