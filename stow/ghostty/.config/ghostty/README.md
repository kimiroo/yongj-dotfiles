# ghostty

터미널은 다른 화면 요소의 팔레트에서 **예외**입니다. 사용자는 터미널에서 색을 덮어쓰지 않은 기본 색을 선호합니다.

| 파일 | 내용 |
|---|---|
| `config.ghostty` | 글꼴(CodexMono EA Nerd 12), 창 테두리 없음, 여백, `theme =` 한 줄 |
| `themes/plain` | 일부러 비워 둠: 색 설정이 없어서 Ghostty 기본 색 그대로 (**기본값**) |
| `themes/baseline` | desktop-baseline 팔레트(어두운 회색 + NixOS 파랑) |

바꾸는 법: `config.ghostty`의 `theme = plain` → `theme = baseline`, 그 다음 Ghostty 창에서 Ctrl+Shift+, (다시 읽기).
