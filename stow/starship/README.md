# starship

zsh 프롬프트 ([Starship](https://starship.rs)). 설정은 예전 레포(`kimiroo/yongj-desktop`의 `zsh/starship*.toml`) 그대로.

- `starship.toml`: 두 줄. 1줄 = (SSH일 때만 user@host) 경로 · git 브랜치 [상태] · venv, 2줄 = `❯` (직전 명령 성공 초록 / 실패 빨강).
  Nerd Font 아이콘(터미널 글꼴 CodexMono EA Nerd). 시간·자원 표시는 없음
- `starship-plain.toml`: 같은 내용을 ASCII로. 텍스트 콘솔(`TERM=linux` 등)에서 `.zshrc`가 이걸 고름
- 아이콘 글자를 손으로 고치면 깨지기 쉬움: 고친 뒤 `python3 -c` 등으로 코드포인트 확인

## 설치
Fedora·Terra에 패키지가 없어 **공식 릴리스 바이너리**를 `~/.local/bin`에 (dnf 밖이라 업데이트는 수동, Nix로 옮기면 그쪽으로).
예전 레포도 빌드가 아니라 공식 설치 스크립트(미리 빌드된 바이너리)였음; cargo로 빌드한 건 hyperfine.
```sh
v=$(curl -sSL https://api.github.com/repos/starship/starship/releases/latest | jq -r .tag_name)
f=starship-x86_64-unknown-linux-musl.tar.gz; d=$(mktemp -d); cd "$d"
curl -sSLO "https://github.com/starship/starship/releases/download/$v/$f" && curl -sSLO "https://github.com/starship/starship/releases/download/$v/$f.sha256"
echo "$(cat $f.sha256)  $f" | sha256sum -c && tar xzf "$f" && install -m 755 starship ~/.local/bin/ && cd - && rm -rf "$d"
stow -d ~/.config/desktop-baseline/stow -t ~ starship
```
업데이트 = 같은 명령. 버전: `starship --version`
