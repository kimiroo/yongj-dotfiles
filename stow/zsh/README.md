# zsh

기본 셸. **프레임워크 없는 순수 zsh** (oh-my-zsh 안 씀, 12-07 결정: 쓰는 기능이 적고, 나중에 Nix home-manager로
옮기면 `programs.zsh`가 같은 일을 함). 예전 레포(`kimiroo/yongj-desktop`의 `zsh/`)에서 가져온 것: venv 자동 켜기,
CLI 자동완성 캐시, `EDITOR=nvim`, Starship 프롬프트(→ `stow/starship`).

| 파일 | 내용 |
|---|---|
| `.zshenv` | 모든 zsh(스크립트 포함): `~/.local/bin` 경로, `EDITOR`/`VISUAL` = nvim |
| `.zshrc` | 대화형: 히스토리, 키, 자동완성, venv, fzf, 프롬프트, 플러그인 |

## 기능
- **히스토리**: `~/.local/state/zsh/history`, 5만 줄, 열린 터미널끼리 공유, 앞에 공백 넣은 명령은 안 남김
- **키**: bash와 같은 emacs식. ↑/↓ = 지금까지 친 글자로 시작하는 기록, Ctrl+←/→ 단어 이동, Ctrl+Backspace 단어 지우기(`/`·`.`에서 멈춤)
- **자동완성**: Tab 두 번 = 목록에서 화살표로 고르기, 대소문자 무시. git·podman은 기본 제공, pip·kubectl·helm·docker는
  설치돼 있으면 하루 한 번 만들어 `~/.cache/zsh`에 저장(매번 실행하면 느려서)
- **venv**: `.venv/` 또는 `venv/`가 있는 폴더로 cd하면 켜고, 나오면 끔
- **fzf**: Ctrl+R 히스토리 검색, Ctrl+T 파일 고르기, Alt+C 폴더 이동
- **제안**: 치는 도중 히스토리에서 흐릿하게 이어 보여 줌, → 또는 End로 채택 (zsh-autosuggestions)
- **fastfetch**: 터미널을 열면 시스템 정보 표시(기본 설정). `zsh -c`·파이프일 땐 안 함, `NO_FASTFETCH=1 zsh`로 끄기. 드롭다운 터미널(Super+`)은 Mango가 이 값을 줘서 안 뜸
- **색**: 명령이 맞으면 초록, 없는 명령이면 빨강 (zsh-syntax-highlighting, 맨 마지막에 불러야 함)
- 빠진 패키지는 건너뜀(Starship이 없으면 간단한 프롬프트)

## 설치
```sh
sudo dnf install zsh zsh-autosuggestions zsh-syntax-highlighting fzf
stow -d ~/.config/desktop-baseline/stow -t ~ zsh
chsh -s /usr/bin/zsh        # 기본 셸 바꾸기(비밀번호 물음). 다시 로그인하면 적용, 새 Ghostty 창은 바로
```
되돌리기: `chsh -s /bin/bash`. `.bashrc`는 그대로 둠.

## 확인
- 시작 시간: `time zsh -i -c exit` → 0.04초(12-07 측정; 같은 구성에 캐시 검사가 안 먹으면 0.17초였음)
- 자동완성 다시 만들기: `rm -rf ~/.cache/zsh` 후 새 터미널
