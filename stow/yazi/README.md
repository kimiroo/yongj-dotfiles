# yazi

터미널 파일 관리자 ([yazi](https://yazi-rs.github.io)). 3단 화면(상위 폴더 / 지금 폴더 / 미리보기), Ghostty 안에서
사진·PDF·동영상 미리보기가 그림으로 나옴. 설정 파일은 아직 없음(기본값) — 바꿀 게 생기면 이 폴더에 `.config/yazi/`.

- 실행: `y` (끝낼 때 마지막 폴더로 셸도 이동, `.zshrc`의 함수) 또는 `yazi`(이동 안 함)
- **기본 파일 관리자**(12-07, nautilus 대신): Super+E = 새 Ghostty 창에서 yazi. 폴더 열기(런처 Ctrl+Enter, 다른 앱의
  "폴더 열기")도 yazi: `.local/share/applications/yazi.desktop`(`ghostty --confirm-close-surface=false -e yazi <폴더>`; 닫을 때 "실행 중인데 닫을까요?" 확인 없음) + 기본 앱 지정
  `xdg-mime default yazi.desktop inode/directory`(→ `~/.config/mimeapps.list`, 저장소 밖이라 새 설치 때 한 번 실행)
- **휴대폰(MTP)·공유 폴더(SMB)**: gvfs가 연결하고 yazi는 그 폴더를 엶(`/run/user/$UID/gvfs/…`, `cd`로도).
  `gio mount -li`(연결된 MTP 기기 보기) → `gio mount mtp://<기기>/`, `gio mount smb://서버/공유` (암호를 물음),
  끊기 `gio mount -u <주소>`. 필요한 것: `gvfs gvfs-mtp gvfs-smb`(Workstation 기본, 최소 설치면 설치)
- 키: `h j k l`/방향키 이동, Enter 열기, Space 선택, `y` 복사 `x` 잘라내기 `p` 붙여넣기, `d` 휴지통, `a` 새로 만들기,
  `r` 이름 바꾸기, `/` 찾기, `z` 자주 간 폴더(zoxide), `.` 숨김 파일, `q` 끝내기, `~` 도움말

## 설치
`stow -d ~/.config/desktop-baseline/stow -t ~ yazi` (폴더 열기용 .desktop) + 위 `xdg-mime` 한 줄, 그리고 바이너리:
Fedora 공식 저장소에 없음(개인 COPR만 있어 안 씀) → **공식 릴리스 바이너리**를 `~/.local/bin`에 (Starship과 같은 방식,
업데이트는 같은 명령). 체크섬은 GitHub가 릴리스 파일마다 보여 주는 sha256(`gh` 필요).
```sh
v=$(gh release view -R sxyazi/yazi --json tagName -q .tagName); f=yazi-x86_64-unknown-linux-gnu.zip; d=$(mktemp -d); cd "$d"
gh release download "$v" -R sxyazi/yazi -p "$f"
sum=$(gh api repos/sxyazi/yazi/releases/tags/$v -q ".assets[]|select(.name==\"$f\")|.digest" | cut -d: -f2)
echo "$sum  $f" | sha256sum -c && unzip -q "$f" && install -m 755 ${f%.zip}/yazi ${f%.zip}/ya ~/.local/bin/ \
  && install -D -m 644 -t ~/.local/share/zsh/site-functions ${f%.zip}/completions/_yazi ${f%.zip}/completions/_ya
cd - && rm -rf "$d"
```
미리보기·검색 보조(Fedora 공식): `sudo dnf install fd-find zoxide ffmpegthumbnailer`
(나머지 ripgrep·fzf·poppler-utils·ffmpeg-free·7zip·ImageMagick·jq는 이미 설치됨). 버전: `yazi --version`
