# wine-sni-bridge — Wine/Proton 트레이 아이콘을 Waybar 트레이로

Wine·Proton 앱(카카오톡, 넥슨 NGS 등)은 트레이 아이콘을 옛 X11 방식(XEmbed)으로 내보낸다. Waybar는 새 방식(SNI)만
받으므로 받아 줄 곳이 없으면 Wine이 아이콘을 **따로 커다란 창**으로 띄운다. 이 다리 프로그램이 X11 트레이 자리를
차지하고 아이콘을 SNI로 넘겨 Waybar 트레이에 보이게 한다. 좌클릭/가운데/우클릭은 아이콘에 그대로 전달.

- 출처: https://github.com/waliori/wine-sni-bridge (MIT, `LICENSE`), 커밋 `676c5dd` (2026-05-24) + **우리 패치 하나**
  (`desktop-baseline.patch`, 12-07): 아이콘을 창에 그려진 그림(CopyArea)에서 먼저 가져오고, `_NET_WM_ICON`은 약 5초 뒤
  그림이 안 나올 때만 씀. Wine/Proton 트레이 창의 `_NET_WM_ICON`은 Wine 기본 창 그림이라 아이콘이 전부 똑같은
  흰 창으로 보였음. 원본 sha256 `01e56c0a42b6c3f759eea6412b9c519673556512c9ac9e1b80868963f70d3b1f`. 2026-12-06 전체 읽고 확인:
  X11·D-Bus만 씀, 네트워크·파일 쓰기·외부 명령 없음
- 의존성: `python3-xlib python3-dbus python3-gobject` (전부 fedora)
- 실행: Mango `exec_once=systemctl --user start wine-sni-bridge` (Xwayland·Waybar가 뜬 뒤라야 해서 로그인 시 자동 시작 안 함).
  X 연결이 끊기면 스스로 끝나고 systemd가 5초 뒤 다시 띄움
- 서비스 연결(새 설치 시 한 번): `systemctl --user link ~/.config/wine-sni-bridge/systemd/wine-sni-bridge.service`
- 로그: `journalctl --user -u wine-sni-bridge` (아이콘이 빠질 때 `BusName.__del__ ... Connection is closed`는 정리 중 무해한 잡음)
- `--byte-order network`: 원본 기본값(native)은 이 Waybar에서 색이 뒤바뀜(빨강 → 짙은 청록). 12-06 가짜 트레이 아이콘으로 시험해서 확인
- 화면 밖(-9999)에 1×1 X11 창(`wine-sni-bridge`)을 하나 만든다 → Mango 창 규칙으로 숨김(mango config 참고)
- 왜 이것: KDE `xembedsniproxy`는 Fedora에서 plasma-workspace에만 있고 wlroots 계열에서 키보드 포커스를 뺏는 버그.
  snixembed는 방향이 반대(SNI→XEmbed). Wine 본가의 SNI 지원(MR !2808)은 2023년부터 미병합 —
  병합되어 Wine/Proton이 직접 SNI로 내보내면 이 모듈은 필요 없음. 대안: https://github.com/jmylchreest/xembsni (Rust)
