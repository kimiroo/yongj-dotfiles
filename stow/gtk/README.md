# gtk — GTK3/GTK4 앱을 desktop-baseline 팔레트로

- 다크 = 상단바·팝업과 같은 팔레트(`~/.config/theme/colors.css`), 라이트 = 그 밝은 판
  (바탕 #f3f4f6, 카드 #ffffff, 테두리 #d6dae1, 글자 #1c1f25). 강조색 #5277c3(글자용 강조: 라이트 #3d63b0, 다크 #7ebae4).
- 모서리는 전부 직각(라디오 버튼만 둥글게 — 체크박스와 구분).
- 라이트/다크 전환: `gtk-mode`(Waybar 버튼, Super+Shift+D).

| 파일 | 역할 |
|---|---|
| `.local/share/themes/Baseline{,-dark}/gtk-3.0/gtk.css` | GTK3 테마 = adw-gtk3(-dark) 위에 색만 덮어씀. gtk-mode가 `gtk-theme`을 이 둘로 바꿈 |
| `.config/gtk-3.0/gtk.css` | GTK3 직각(사용자 우선순위라 어떤 테마·앱 CSS보다 우선) |
| `.config/gtk-4.0/gtk.css` | GTK4/libadwaita 색(라이트 기본 + `@media (prefers-color-scheme: dark)`) + 직각 |

필요 패키지: `adw-gtk3-theme`(fedora, 이미 설치). gtklock도 `Baseline-dark` 사용.
Flatpak 앱은 이 파일들을 못 봄(필요하면 나중에 override).
