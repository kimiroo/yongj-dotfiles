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
| Alt+Tab / Alt+Shift+Tab | 윈도우식 창 전환: 가운데 작은 썸네일 패널(포커스된 모니터의 지금 태그만. "모든 모니터의 지금 태그"는 Mango에 없음), Alt 떼면 선택 (예전 overcircle 대체) |
| Super+Backspace | 직전 창으로 왕복 (focuslast) |
| Super+` | 드롭다운 터미널 (Ghostty, 화면 위 가운데, 어느 태그에서든 같은 창) |
| Super+,/. / Super+Shift+,/. | 왼쪽/오른쪽 모니터 포커스 / 창 보내기 (Alt+Shift·Super+Alt+←/→ 대체) |
| Super+H/J/K/L, Super+방향키 | 포커스 이동 (같은 동작. vim 키는 nvim 연습 겸) |
| Super+Shift+H/J/K/L, Super+Shift+방향키 | 창 위치 바꾸기 |
| Super+1~9 / Super+Shift+1~9 | 태그 가기 / 창을 그 태그로 보내기 (i3) |
| Super+Ctrl+←/→ | 이전/다음 태그 (윈도우 가상 데스크톱 습관) |
| Super+Ctrl+Shift+←/→ | 창을 들고 이전/다음 태그로 |
| Super+M | 최대화(바는 남기고 아래 영역을 채움) — 12-07, Alt+A에서 |
| Super+Shift+F | 가짜 전체 화면(앱만 전체 화면으로 앎, 창은 타일 그대로) — Alt+Shift+F에서 |
| Super+Shift+Space | 띄우기 ↔ 타일 — Alt+\\에서 |
| Super+- | 스크래치패드 보이기/숨기기 — Alt+Z에서 |
| Super+R → 조절 모드 | 방향/HJKL = 창 크기, Shift+방향/HJKL = 띄운 창 옮기기, Esc·Enter·Super+R = 나가기. 바에 ADJUST 표시 (i3 resize 모드; 마우스: Super+왼쪽 끌기 옮기기, 오른쪽 끌기 크기) — Ctrl+Alt·Ctrl+Shift+방향에서 |
| Super+Shift+R | 설정 다시 읽기 (전에 Super+R) |
| Super+O | 창을 항상 위에(전체 화면 위에도) 켜기/끄기 — 레퍼런스 창용, 띄운 창과 같이 쓰면 좋음 |
| Alt+F4 | 닫기(윈도우 습관, 남김) |
| (Ctrl+1~9, Alt+1~9, Ctrl+←/→, Alt+방향키) | 앱에 돌려줌 (12-06) |
| (Alt+Enter/Q/F/A/Z/E/X/\\, Alt+Shift+F/X/Z/R/Enter, Ctrl+Alt+방향, Ctrl+Shift+방향) | 앱에 돌려줌 (12-07). 지운 것: 스크롤러·dwindle 배치 키(모든 태그가 tile), 틈 조절 키 |
| (마우스 가운데 클릭) | 앱에 돌려줌 (예전: 창 최대화) |

## 초안 (아직 미적용)
**실행·시스템**: Super+Space 런처 · Super+E 파일(적용, Nautilus) · Super+V 클립보드 · Super+N 알림 센터 ·
Super+Escape 잠금 · Super+Shift+Escape 전원 메뉴(적용) · 캡처(위 "이미 적용") ·
Super+Shift+C 설정 다시 읽기 · Super+Shift+D GTK 라이트/다크

**창**: Super+Q·Alt+F4 닫기(적용) · Super+방향키 포커스(HJKL과 같은 동작) · Super+Shift+방향 창 위치 · Super+R 조절 모드(적용) ·
Super+Up/Down 위아래 포커스(방향키 체계) · Super+Shift+Space 띄우기/타일(적용) ·
Super+W 레이아웃 바꾸기 · Super+−/Super+Shift+− 스크래치패드 · Alt+Tab 창 전환 · Super+Tab 오버뷰

**모니터**: (적용됨) · Super+Shift+,/. 창을 옆 모니터로

**앱에 돌려줄 것**: (12-07 완료)

## 정할 것
1. ~~Super+L~~ → HJKL 포커스(오른쪽). 잠금은 Super+Escape 유지(12-06)
2. ~~Super+D~~ → 안 씀(바탕화면 보기 스크립트 만들었다가 삭제, 12-06)
3. ~~Super+Up/Down~~ → 포커스 이동(i3)으로. 최소화는 작업 표시줄이 없어 되살리기 불편 → 안 씀. 전체 화면은 Super+F(적용, 12-06)
4. ~~남은 Alt 키 정리~~ → 12-07 Super로 옮김(위 표). 써 보며 조정

## Good to know (나중에 시도)

- **창 묶기(그룹, 탭처럼)**: 여러 창을 한 칸에 겹쳐 두고 위 탭 막대로 오감. 창을 많이 여는 습관에 유용할 듯.
  - `groupjoin,left|right|up|down`: 그 방향 창과 묶기 · `groupfocus,next|prev`: 묶음 안에서 전환 · `groupleave`: 빼기
  - `togglegroupbar`: 탭 막대 켜고 끄기. 막대 색은 `group_bar_decorate_*`로 이미 팔레트에 맞춰 둠
  - 키 후보: Super+Ctrl+H/J/K/L 묶기, Super+W 묶음 안 전환, Super+Ctrl+U 빼기 (써 보고 결정)
- `view_insert,prev|next`: 지금 태그 옆에 빈 태그 끼워 넣고 이동
- `focus_window_or_workspace,dir`: 그 방향에 창이 없으면 옆 태그로 넘어가는 포커스 (HJKL에 써 볼 만함)
- Alt+Tab 범위 바꾸기: 지금 `next`(포커스된 모니터의 지금 태그). `all_tag_next`(이 모니터 모든 태그) / `all_next`(모든 모니터·태그). 예전 반쯤 오버뷰는 `overcircle,next`
- `toggle_special_tag` / `tag_special_tag`: 타일 배치되는 스크래치패드(오버레이 태그)
