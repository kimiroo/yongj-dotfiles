# 단축키 — 초안 (집에서 써 보며 다듬기)

방향(2026-12-06): **i3 위주 + 윈도우 습관 + Super 중심**을 섞음. 창 관리는 Super로 모으고 Ctrl/Alt 조합은 앱에 돌려줌.
적용은 `stow/mango/.config/mango/config.conf`의 `bind=` 줄. 바꾸면 이 표도 같이 고칠 것.

## 이미 적용
| 키 | 동작 |
|---|---|
| Super+T, Super+Enter | 터미널 (Ghostty) — Super+T는 Hyprland 때 습관 |
| Super+F | 전체 화면 토글 (i3) |
| Super+Shift+S | 캡처 선택 창 (Region / Window / Monitor / All, 복사 + 저장) |
| Super+PrtScr / PrtScr | 현재 모니터 저장+복사 / 복사만 |
| Super+Shift+PrtScr / Shift+PrtScr | 전체 화면 저장+복사 / 복사만 |
| Super+Shift+Escape | 전원 메뉴 (바 전원 버튼과 같은 패널) |
| Super+H/J/K/L, Super+방향키 | 포커스 이동 (같은 동작. vim 키는 nvim 연습 겸) |
| Super+Shift+H/J/K/L, Super+Shift+방향키 | 창 위치 바꾸기 |
| Super+1~9 / Super+Shift+1~9 | 태그 가기 / 창을 그 태그로 보내기 (i3) |
| Super+Ctrl+←/→ | 이전/다음 태그 (윈도우 가상 데스크톱 습관) |
| Super+Ctrl+Shift+←/→ | 창을 들고 이전/다음 태그로 |
| (Ctrl+1~9, Alt+1~9, Ctrl+←/→, Alt+방향키) | 앱에 돌려줌 (12-06) |
| (마우스 가운데 클릭) | 앱에 돌려줌 (예전: 창 최대화) |

## 초안 (아직 미적용)
**실행·시스템**: Super+Space 런처 · Super+E 파일 · Super+V 클립보드 · Super+N 알림 센터 ·
Super+Escape 잠금 · Super+Shift+Escape 전원 메뉴(적용) · 캡처(위 "이미 적용") ·
Super+Shift+C 설정 다시 읽기 · Super+Shift+D GTK 라이트/다크

**창**: Super+Q·Alt+F4 닫기 · Super+방향키 포커스(HJKL과 같은 동작) · Super+Shift+방향 창 위치 · Super+Ctrl+방향 크기 ·
Super+Up/Down 위아래 포커스(방향키 체계) · Super+Shift+Space 띄우기/타일 ·
Super+W 레이아웃 바꾸기 · Super+−/Super+Shift+− 스크래치패드 · Alt+Tab 창 전환 · Super+Tab 오버뷰

**모니터**: Super+,/. 모니터 포커스 · Super+Shift+,/. 창을 옆 모니터로

**앱에 돌려줄 것(지금 Mango가 가로챔)**: Alt+Q/F/A/Z/X/E/\\, Alt+Enter, Ctrl+Alt+방향키(크기), Ctrl+Shift+방향키(이동)

## 정할 것
1. ~~Super+L~~ → HJKL 포커스(오른쪽). 잠금은 Super+Escape 유지(12-06)
2. ~~Super+D~~ → 안 씀(바탕화면 보기 스크립트 만들었다가 삭제, 12-06)
3. ~~Super+Up/Down~~ → 포커스 이동(i3)으로. 최소화는 작업 표시줄이 없어 되살리기 불편 → 안 씀. 전체 화면은 Super+F(적용, 12-06)
4. 지금 쓰는 키 중 남길 것 (Alt+Enter 터미널, Alt+방향 포커스 등)
