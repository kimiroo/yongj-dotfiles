# ghostty

터미널은 다른 화면 요소의 팔레트에서 **예외**: 꾸미지 않은 전통 색.

| 파일 | 내용 |
|---|---|
| `config.ghostty` | 글꼴(CodexMono EA Nerd 12), 창 테두리 없음, 여백, 배경 반투명 0.5(뒤 창·바탕화면이 흐리게 비침, Mango `blur=1` `blur_optimized=0`), `theme = xterm`, `bold-is-bright`(굵은 글씨 = 밝은 색, 콘솔처럼), `minimum-contrast = 3`(너무 어두운 글씨는 배경 대비 3배까지 자동으로 밝힘) |
| `themes/xterm` | xterm·텍스트 콘솔(kmscon) 기본 팔레트 그대로: 배경만 진한 회색 `#1a1a1a`(검정은 너무 시커매서), 빨강 `#cd0000` / 밝은 빨강 `#ff0000`, 초록 `#00cd00` / `#00ff00` … (값은 `man kmscon`의 `--palette-*` 기본값) |

- 12-07: Ghostty 기본 색(`plain`)·데스크톱 팔레트(`baseline`) 테마는 지움 → git 기록 `667c95f`
- 글꼴: CodexMono EA의 한글은 두 칸 자리보다 좁아 띄엄띄엄 보임. Monoplex KR에 Nerd 아이콘을 입히면 어긋나서 이걸 씀
