# screenshot — 캡처 (자유 선택 / 창 / 현재 모니터 / 전체 화면)

| 키 | 동작 |
|---|---|
| Super+Shift+S | 누른 순간 화면을 멈추고(전체를 찍어 덮음) 선택 창(마우스 있는 모니터 위쪽 가운데): Region / Window / Monitor / All — 클릭 또는 R W M A, Esc·바깥 클릭 = 취소. 복사 + 저장 |
| Super+PrtScr | 현재 모니터(마우스 아래) → 저장 + 클립보드 |
| PrtScr | 현재 모니터 → 클립보드만 |
| Super+Shift+PrtScr | 전체 화면(모든 모니터) → 저장 + 클립보드 |
| Shift+PrtScr | 전체 화면 → 클립보드만 |

- 스크립트: `~/.config/screenshot/screenshot region|window|monitor|all [--save] [--delay 초]`
- 항상 클립보드에 PNG 복사. `--save`면 `$(xdg-user-dir PICTURES)/Screenshots/날짜_시각.png`에도 저장하고
  알림의 Open 버튼으로 열기. 저장 안 한 것은 `$XDG_RUNTIME_DIR`의 임시 파일(로그아웃하면 사라짐)
- 창 선택: 지금 보이는 창 테두리 중 하나를 클릭(Mango `mmsg`로 창 위치를 받아 slurp에 넘김).
  찍기는 창 단위 캡처(`grim -T <foreign_toplevel_id>`) → 다른 창에 가려져도 그 창 내용만 온전히(테두리 제외).
  Mango 0.19 + Firefox는 `Invalid stride`로 실패 → 화면에 보이는 영역으로 대신 찍고 알림에 "(visible area)" 표시.
  (Ghostty 등은 성공. Mango가 고치면 Firefox도 자동으로 창 단위로 찍힘)
- 선택 창은 Quickshell `Freeze.qml`(12-07, 전에는 `popups/Screenshot.qml`): `screenshot freeze`가 grim으로 전체를 한 장
  (`$XDG_RUNTIME_DIR/screenshot-freeze.png`, 약 0.1초) 찍고 `qs ipc call shot freeze`로 넘김 → 모니터마다 그 사진으로 덮음(영상·툴팁·메뉴가
  누른 순간 그대로). Region(그 위에서 드래그, 크기 표시)·Monitor·All은 그 사진에서 자름(`screenshot frozen`, magick).
  Window는 덮개를 치우고 창을 고름(slurp): 다른 창에 안 가려졌으면 그것도 멈춘 사진에서 자름(누른 순간의 포커스 모양, 그림자 여백 없음;
  Mango 테두리(`borderpx`, 기본 2) 안쪽만, `border_radius`를 켜면 모서리는 투명하게 깎음),
  가려졌으면 지금처럼 창 단위로 찍음(`grim -T`, 가려진 부분까지; 찍기 전에 원래 포커스 창에 포커스를 돌려줌). 덮개 층은 Mango 흐림·애니메이션 끔(`layer_name:screenshot`)
- 도구: grim, slurp, wl-clipboard, libnotify, ImageMagick(magick) (전부 fedora). slurp 색은 팔레트
