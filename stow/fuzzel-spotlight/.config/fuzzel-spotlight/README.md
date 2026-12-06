# fuzzel-spotlight

fuzzel로 만든 앱 런처 + 파일 검색. PowerToys Run처럼 평소엔 앱 런처이고,
접두어를 붙이면 파일을 찾습니다.

- **앱**: 단축키 → fuzzel에 앱 목록(아이콘, 자주 쓴 앱이 위로) → Enter로 실행
- **파일**: `f 검색어` 또는 `file:검색어` → Enter → 결과 창 → Enter로 열기
  - 검색어를 공백으로 나누면 모두 포함된 것만(AND). 대소문자 무시. 한글 OK
  - 파일 이름에 검색어가 있는 결과가 경로에만 있는 결과보다 위
  - 숨김 파일/폴더, `node_modules`, `.git`, Windows 시스템 폴더는 기본적으로 제외
- 앱 이름과 겹쳐서 Enter가 앱을 고르면 **Shift+Enter**(입력한 글자 그대로 보내기)

## 동작 방식

파일 목록을 매번 훑지 않고 **plocate 색인**에서 찾습니다. 검색은 수십 ms.

| 색인 | 대상 | 갱신 |
|---|---|---|
| 홈 | `$HOME` (외부 경로 제외) | 15분마다 + 런처를 열 때마다(백그라운드, 1초 미만) |
| 외부 | `external_roots` (외장/NTFS 드라이브, NFS/SMB) | 30분마다 |
| 시스템 | 배포판의 `/var/lib/plocate/plocate.db` | 배포판이 매일. `/usr`, `/etc` 등 홈/외부 밖에만 사용 |

- 색인은 파일 **이름만** 담습니다(내용 X). `updatedb`는 바뀌지 않은 폴더를 다시
  읽지 않아 갱신이 가볍습니다.
- 파일 검색 시 홈 색인 갱신이 진행 중이면 최대 `wait_for_update`초 기다립니다.
  그래서 방금 만든 파일도 찾힙니다.
- 홈 색인은 네트워크 파일시스템(NFS/SMB 등)을 건너뜁니다. 공유 폴더는
  `external_roots`에 넣으세요(30분 주기).
- 배포판의 `/etc/updatedb.conf`는 쓰지 않습니다(`--config-file /dev/null`).
  어느 배포판에서든 같은 규칙으로 동작하게 하려는 것.

## 필요한 것

| 프로그램 | Fedora | Arch | Debian/Ubuntu |
|---|---|---|---|
| fuzzel | `fuzzel` | `fuzzel` | `fuzzel` |
| plocate, updatedb | `plocate` | `plocate` | `plocate` |
| Python 3.11+ (tomllib) | `python3` | `python` | `python3` |
| gio (앱 실행) | `glib2` | `glib2` | `libglib2.0-bin` |
| xdg-open (파일 열기) | `xdg-utils` | `xdg-utils` | `xdg-utils` |
| 터미널 (터미널 앱용) | `config.toml`의 `terminal` | | |

systemd 사용자 세션이 필요합니다(타이머).

## 설치

```sh
# 1. 이 폴더를 ~/.config/fuzzel-spotlight 에 둔다 (dotfiles에서 복사/링크)
# 2. 설치 스크립트: 의존성 확인 → systemd 타이머 연결/활성화 → 첫 색인
~/.config/fuzzel-spotlight/install.sh
# 3. 아래 '단축키'를 컴포지터 설정에 추가
```

설치 스크립트가 바꾸는 것:
- `~/.config/systemd/user/`에 이 폴더의 유닛 4개로 가는 링크(`systemctl --user link`)
- 타이머 2개 활성화
- 색인은 `~/.cache/fuzzel-spotlight/`에 생성

## 단축키

경로에 사용자 이름을 넣지 않도록 셸을 거쳐 `$HOME`을 씁니다.

```ini
# Mango (~/.config/mango/config.conf)
bind=SUPER,space,spawn_shell,$HOME/.config/fuzzel-spotlight/spotlight
```

```ini
# Hyprland
bind = SUPER, space, exec, $HOME/.config/fuzzel-spotlight/spotlight
# Sway
bindsym $mod+space exec $HOME/.config/fuzzel-spotlight/spotlight
```

```kdl
// niri
Mod+Space { spawn "sh" "-c" "$HOME/.config/fuzzel-spotlight/spotlight"; }
```

## 설정

`config.toml` (이 폴더). 주요 항목:

- `prefixes`: 파일 검색 접두어. 기본 `["f ", "file:"]`
- `external_roots`: 느린/외부 경로. 기본 `["~/tmp_mnt"]`. 바꾼 뒤
  `spotlight --update external`
- `show_hidden`: 숨김 파일도 보일지. 기본 `false` (그래서 `~/.config` 안의 파일은 안 나옴)
- `exclude_names`: 제외할 폴더/파일 이름
- `terminal`: 터미널 앱 실행 명령. 기본 `["ghostty", "-e"]`
- `system_db`: 시스템 색인 경로. `""`이면 사용 안 함

fuzzel의 모양(색, 글꼴 등)은 `~/.config/fuzzel/fuzzel.ini`에서 바꿉니다.
이 모듈은 창 너비와 프롬프트만 지정합니다.

## 명령

```sh
spotlight                    # 런처 열기
spotlight --search 보고서     # 터미널에서 파일 검색 (GUI 없이)
spotlight --update home      # 홈 색인 갱신 (external / all)
spotlight --status           # 색인 위치와 마지막 갱신 시각
systemctl --user list-timers 'fuzzel-spotlight*'   # 타이머 확인
```

## 파일

```
fuzzel-spotlight/
├── README.md        이 문서
├── spotlight        본체 (Python)
├── config.toml      설정
├── install.sh       설치 (타이머 연결/활성화, 첫 색인)
├── uninstall.sh     제거 (타이머 해제, 색인 삭제. 이 폴더는 남김)
└── systemd/         홈 15분 / 외부 30분 갱신 유닛
```

생성되는 것(백업 불필요): `~/.cache/fuzzel-spotlight/` (색인, 앱 사용 빈도 캐시, 잠금 파일)

## 제거

```sh
~/.config/fuzzel-spotlight/uninstall.sh
# 그리고 컴포지터 단축키 줄 삭제
```

## 알려진 한계

- 검색어를 치는 동안 결과가 실시간으로 바뀌지 않습니다(Enter 후 결과 창).
  fuzzel은 목록을 처음에 한 번만 받기 때문.
- 결과 창에서 fuzzel로 한 번 더 좁혀 볼 수 있습니다(퍼지 매칭).
- 시스템 색인은 하루 한 번 갱신이라, `/usr` 등에 오늘 설치된 파일은 내일 나옵니다.
- 터미널 앱(`Terminal=true`)은 `Exec`의 `%f` 같은 인자를 버리고 실행합니다.

## 왜 이렇게 만들었나 (설계 메모)

- fuzzel에 파일 전체를 넘기는 방식(초기 버전)은 12.6만 개에서 0.5~1초 지연,
  파일이 늘수록 더 느려짐 → 앱 목록만 넘기고 파일은 요청 시에만 검색.
- 매번 `find`/`fd`로 훑는 방식은 로컬에선 0.2~0.6초지만 NTFS/NFS/SMB에서 느림
  → 색인(plocate) 사용. 검색은 디스크를 건드리지 않음.
- Vicinae(자체 색인)는 한글 파일명 검색이 안 됐고 상주 메모리 ~440MB.
  rofi는 한글 입력이 사실상 안 됨.
