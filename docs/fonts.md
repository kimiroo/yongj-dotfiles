# 글꼴 — Fedora 45 기본 구성 분석 (2026-12-06)

나중에 다른 배포판이나 Nix로 옮길 때 "웹에서 글꼴이 이상하게 나오는" 문제를 피하려고 정리.

## 새로 설치할 때 깔 것 (Fedora 최소 설치 / NixOS, 12-07 정리)

최소 설치(Fedora Everything netinstall "Minimal")에는 글꼴이 거의 없음(Workstation의 `default-fonts-*` 그룹이 없음).
아래만 깔면 지금과 같게 나옴. **필수** = 이 저장소 설정이 이름으로 부르는 글꼴, 없으면 글자·아이콘이 깨짐.

| 역할 | 누가 부르나 | Fedora | nixpkgs(추정, 옮길 때 확인) |
|---|---|---|---|
| **sans** Pretendard JP Variable | Quickshell `Theme.font`, GTK, fontconfig sans | 직접(`/usr/local/share/fonts`, 아래 표) | `pretendard`(JP판 여부 확인) 또는 직접 |
| **mono** CodexMono EA Nerd | Ghostty, Quickshell `Theme.mono`(Nerd 아이콘), fontconfig mono | 직접(사용자 저장소) | 직접 패키징 |
| **아이콘** Font Awesome 7 Free | Quickshell `Theme.icons`(바·메뉴 아이콘 전부) | `fontawesome-7-free-fonts` | `font-awesome`(7 버전인지 확인) |
| 이모지 | 알림·웹·터미널 | `google-noto-color-emoji-fonts` | `noto-fonts-color-emoji` |
| 중국어 한자·기타 CJK 대체 | Pretendard JP에 없는 글자 | `google-noto-sans-cjk-vf-fonts` | `noto-fonts-cjk-sans` |
| serif(웹) | fontconfig serif | `google-noto-serif-vf-fonts`, `google-noto-serif-cjk-vf-fonts` | `noto-fonts`, `noto-fonts-cjk-serif` |
| 라틴 기본·기호 대체 | 글자가 없을 때 | `google-noto-sans-vf-fonts`, `google-noto-sans-symbols-vf-fonts`, `google-noto-sans-symbols-2-fonts` | `noto-fonts` |
| 수학(수식·기호) | 웹 수식(MathML, Wikipedia), 문서 | `google-noto-sans-math-fonts`, `stix-fonts` | `noto-fonts`(Math 포함 여부 확인), `stix-two` |
| MS 글꼴 대체(Arial, Calibri…) | 웹·문서 | `liberation-{sans,serif,mono}-fonts`, `google-carlito-fonts`, `google-crosextra-caladea-fonts` | `liberation_ttf`, `carlito`, `caladea` |

- 빼도 되는 것: Noto Sans Mono(·CJK), Adwaita Sans/Mono, Cantarell, urw-base35 — 우리 설정이 안 부름
  (GNOME 앱 기본값·PDF용; 필요해지면 그때).
- Fedora 한 줄(직접 설치 2개는 따로):
  ```sh
  sudo dnf install fontawesome-7-free-fonts google-noto-color-emoji-fonts google-noto-sans-cjk-vf-fonts \
    google-noto-sans-vf-fonts google-noto-serif-vf-fonts google-noto-serif-cjk-vf-fonts \
    google-noto-sans-symbols-vf-fonts google-noto-sans-symbols-2-fonts google-noto-sans-math-fonts stix-fonts \
    liberation-sans-fonts liberation-serif-fonts liberation-mono-fonts google-carlito-fonts google-crosextra-caladea-fonts
  ```
- NixOS: `fonts.packages = [ ... ]`에 위 nixpkgs 이름 + 직접 글꼴 2개(`stdenvNoCC.mkDerivation`로 ttf 복사),
  `fonts.enableDefaultPackages = false`로 두고 `fonts.fontconfig.defaultFonts`는 안 써도 됨 —
  `stow/fontconfig`의 `fonts.conf`가 sans/mono/한글 사이트 이름을 정함(그건 그대로 stow).
- 확인: 아래 "다른 배포판/Nix로 옮길 때"의 `fc-match` 명령이 이렇게 나오면 됨:
  sans-serif → Pretendard JP Variable, serif → Noto Serif, monospace → CodexMono EA Nerd, emoji → Noto Color Emoji,
  Arial → Liberation Sans, Calibri → Carlito, 그리고 `fc-list | grep -c "Font Awesome 7"`가 0이 아님.

## 왜 Fedora에서는 serif로 잘못 대체되는 일이 거의 없나

웹페이지가 `Arial`, `Calibri`처럼 **설치돼 있지 않은 글꼴**을 요청하면 fontconfig가 대신할 글꼴을 고른다.
Fedora는 이걸 세 겹으로 막아 둔다.

1. **크기가 같은 대체 글꼴 + 별칭 규칙** (`/etc/fonts/conf.d/30-metric-aliases.conf` 등)
   | 요청 | 실제 | 패키지 |
   |---|---|---|
   | Arial | Liberation Sans | liberation-sans-fonts |
   | Times New Roman | Liberation Serif | liberation-serif-fonts |
   | Courier New | Liberation Mono | liberation-mono-fonts |
   | Calibri | Carlito | google-carlito-fonts |
   | Cambria | Caladea | google-crosextra-caladea-fonts |
   | Helvetica | Nimbus Sans | urw-base35-nimbus-sans-fonts |
   | Segoe UI | Adwaita Sans | adwaita-sans-fonts |
   - Google Sheets 기본 글꼴이 Arial → Liberation Sans(가로폭까지 같음)로 나옴. Arch 최소 설치에는 이런 대체
     글꼴과 규칙이 없어서, 모르는 이름이 기본값(종종 serif 계열)으로 떨어지는 일이 생김.
2. **모든 일반 이름에 기본 글꼴 지정** (`default-fonts-*` 메타 패키지, 그룹으로 설치됨)
   | 일반 이름 | 결과 | 메타 패키지 → 실제 패키지 |
   |---|---|---|
   | sans-serif | Noto Sans | default-fonts-core-sans → google-noto-sans-vf-fonts (+ cantarell) |
   | serif | Noto Serif | default-fonts-core-serif → google-noto-serif-vf-fonts |
   | monospace | Noto Sans Mono | default-fonts-core-mono → google-noto-sans-mono-vf-fonts |
   | emoji | Noto Color Emoji | default-fonts-core-emoji → google-noto-color-emoji-fonts |
   | math | Noto Sans Math, STIX | default-fonts-core-math |
   | 한글 sans / serif / mono | Noto Sans CJK KR / Noto Serif CJK KR / Noto Sans Mono CJK KR | default-fonts-cjk-{sans,serif,mono} |
   - 그 밖의 언어별 `default-fonts-<언어>` 수십 개(아랍, 인도계, 태국 등 Noto).
3. **한글이 영문 글꼴에 없으면 글자 단위로 CJK 글꼴로** — `LANG=en_US`인데도 한글(U+AC00)은 sans/serif/mono
   모두 Noto CJK **KR**로 감(일본·중국 모양 한자로 안 빠짐).

## 지금 사용자 지정이 필요한 부분

- `Malgun Gothic`, `Apple SD Gothic Neo`, `Noto Sans KR`, `Nanum Gothic`, `system-ui`, `Roboto`, `Google Sans`
  → 지금은 전부 **Noto Sans**(라틴 전용, 한글은 다시 CJK로)로 감. 한국 사이트가 자주 쓰는 이름이라
  Pretendard 설치 후 별칭으로 Pretendard에 연결할 것.
- 계획: `stow/fontconfig/.config/fontconfig/fonts.conf`
  - sans-serif(한글 포함) → Pretendard, monospace → Codex Mono, 이모지 → Noto Color Emoji
  - 위 한글 사이트 글꼴 이름들 → Pretendard
  - serif는 Noto Serif / Noto Serif CJK KR 그대로

## 직접 설치한 글꼴 (2026-12-06, `/usr/local/share/fonts/`, 패키지 관리 밖)

| 글꼴 | 파일 | 출처 | 비고 |
|---|---|---|---|
| Pretendard JP Variable | `PretendardJPVariable.ttf` | https://github.com/orioncactus/pretendard/releases/latest (v1.3.9, `PretendardJP-1.3.9.zip`) | 한글·가나·한자, 가변 굵기 |
| CodexMono EA Nerd | `CodexMono-EA-Nerd.ttf` | https://github.com/kimiroo/yongj-custom-fonts (`dst/codexmono`) | 고정폭, 한글 포함, Nerd 아이콘, 0에 빗금·합자 끔(사용자 변환) |
| Monoplex KR Nerd | `MonoplexKRNerd-*.ttf` (16개) | 같은 저장소 (`dst/monoplex_kr`) | 고정폭 후보였음, 설정에서 안 씀 → 새 설치엔 불필요 |

- 사용자 저장소(yongj-custom-fonts)는 나중에 라이선스 파일 추가, 깨진 글자 수정 예정.
- 확인용 SHA-256(설치 시점):
  - `CodexMono-EA-Nerd.ttf` 52031f977940f109489e9407fe960260663502cee1c3f705164f451757c7b44e
  - `PretendardJPVariable.ttf` bc1d77db0f3cb9c20986b8939aa8a28d5216552d777d082955da22f420535cbb
- 새 설치: 위 파일을 `/usr/local/share/fonts/`(또는 사용자만 `~/.local/share/fonts/`)에 넣고 `fc-cache -f`.
  Nix에서는 nixpkgs `pretendard`(JP판 포함 여부 확인) + 사용자 저장소를 직접 패키징.

## 다른 배포판/Nix로 옮길 때 챙길 목록

Nix 패키지 이름은 nixpkgs 기준 **추정** — 옮길 때 확인할 것.

| 역할 | Fedora 패키지 | nixpkgs(추정) |
|---|---|---|
| 기본 sans/serif/mono | google-noto-{sans,serif,sans-mono}-vf-fonts | noto-fonts |
| 한중일 | google-noto-{sans,serif,sans-mono}-cjk-vf-fonts | noto-fonts-cjk-sans, noto-fonts-cjk-serif |
| 이모지 | google-noto-color-emoji-fonts | noto-fonts-color-emoji |
| MS 글꼴 대체 | liberation-{sans,serif,mono}-fonts, google-carlito-fonts, google-crosextra-caladea-fonts | liberation_ttf, carlito, caladea |
| PostScript 35종 대체(Helvetica 등) | urw-base35-fonts | (ghostscript 글꼴 / gyre-fonts) |
| GNOME UI | adwaita-sans-fonts, adwaita-mono-fonts, abattis-cantarell-fonts | adwaita-fonts, cantarell-fonts |
| 수학/기호 | google-noto-sans-math-fonts, stix-fonts, gdouros-symbola-fonts, google-noto-sans-symbols* | stix-two, symbola, noto-fonts (기호 포함) |
| 아이콘(Quickshell 바) | fontawesome-7-free-fonts | font-awesome |
| 직접 설치 | Pretendard JP, CodexMono EA Nerd | pretendard, (CodexMono는 직접 패키징) |

- **규칙도 같이 옮겨야 함**: 글꼴만 깔면 1번(별칭)이 빠질 수 있음. NixOS는 `fonts.enableDefaultPackages`와
  `fonts.fontconfig.defaultFonts.{sansSerif,serif,monospace,emoji}`로 2번을, liberation/carlito/caladea 패키지에
  딸린 fontconfig 규칙으로 1번을 채움. 확인 방법은 아래 명령이 Fedora와 같은 결과를 내는지 보기:
  ```sh
  for q in sans-serif serif monospace emoji Arial Calibri "Times New Roman" "sans-serif:charset=AC00"; do
    printf "%-24s -> %s\n" "$q" "$(fc-match "$q" family | cut -d, -f1)"; done
  ```

## 참고: 설치된 글꼴 패키지

`rpm -qa | grep -i font` 기준 174개(메타 패키지 포함). 용량 큰 것: Noto Serif CJK 55MB, Noto Sans CJK 31MB,
Noto Sans Mono CJK 30MB. DejaVu는 기본 설치에 없음.
