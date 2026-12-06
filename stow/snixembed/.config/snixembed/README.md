# snixembed — Wine/X11 트레이 아이콘을 Waybar 트레이로

Wine 앱(카카오톡 등)과 일부 옛 X11 앱은 **XEmbed** 방식 트레이를 씀. Waybar 트레이는 **SNI**
(StatusNotifierItem)만 받으므로, 그대로 두면 Wine이 아이콘을 따로 작은 창에 띄움.
snixembed가 XEmbed 트레이 역할을 하면서 아이콘을 SNI로 바꿔 Waybar에 넘김.

- 출처: https://git.sr.ht/~steef/snixembed (Vala, 작음). Fedora 패키지 없음 → `build.sh`로 직접 빌드.
  (대안 xembedsniproxy는 KDE plasma-workspace 안에만 있어 무거움)
- 설치 위치: `~/.local/bin/snixembed`, 소스: `~/.local/share/src/snixembed` (버전 고정, 기본 0.3.3)
- 실행: Mango `exec_once=sh -c "$HOME/.local/bin/snixembed --fork"`
  (Wine 앱보다 먼저 떠 있어야 함. 이미 켜진 카카오톡은 다시 실행)

## 설치
```sh
sudo dnf install vala gtk3-devel libdbusmenu-gtk3-devel make git
~/.config/snixembed/build.sh
```
