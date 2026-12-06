# fuzzel-spotlight

Quickshell 런처(Super+Space)의 **파일 검색** 부분. 런처 창은
`~/.config/quickshell/popups/Launcher.qml`이고, 이 모듈은 색인과 검색만 맡습니다.
(이름은 처음에 fuzzel 런처로 만들어서 남은 것. fuzzel 부분은 2026-12-07에 뺐습니다.)

- 런처에서 `f 검색어` 또는 `'검색어` → 파일 목록 → Enter 열기, Ctrl+Enter 폴더 열기
  - 검색어를 공백으로 나누면 모두 포함된 것만(AND). 대소문자 무시. 한글 OK
  - 파일 이름에 검색어가 있는 결과가 경로에만 있는 결과보다 위
  - 숨김 파일/폴더, `node_modules`, `.git`, Windows 시스템 폴더는 기본적으로 제외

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

## 필요한 것

| 프로그램 | Fedora | Arch | Debian/Ubuntu |
|---|---|---|---|
| plocate, updatedb | `plocate` | `plocate` | `plocate` |
| Python 3.11+ (tomllib) | `python3` | `python` | `python3` |
| gio (파일 열기, 런처가 씀) | `glib2` | `glib2` | `libglib2.0-bin` |

systemd 사용자 세션이 필요합니다(타이머).

## 설치

```sh
# 1. 이 폴더를 ~/.config/fuzzel-spotlight 에 둔다 (stow)
# 2. 설치 스크립트: 의존성 확인 → systemd 타이머 연결/활성화 → 첫 색인
~/.config/fuzzel-spotlight/install.sh
```

설치 스크립트가 바꾸는 것:
- `~/.config/systemd/user/`에 이 폴더의 유닛 4개로 가는 링크(`systemctl --user link`)
- 타이머 2개 활성화
- 색인은 `~/.cache/fuzzel-spotlight/`에 생성

## 설정

`config.toml` (이 폴더). 주요 항목:

- `external_roots`: 느린/외부 경로. 기본 `["~/tmp_mnt"]`. 바꾼 뒤
  `spotlight --update external`
- `show_hidden`: 숨김 파일도 보일지. 기본 `false` (그래서 `~/.config` 안의 파일은 안 나옴)
- `exclude_names`: 제외할 폴더/파일 이름
- `system_db`: 시스템 색인 경로. `""`이면 사용 안 함

## 명령

```sh
spotlight --search 보고서        # 터미널에서 파일 검색
spotlight --search-typed 보고서  # 같은 것, 줄마다 "d<TAB>경로"(폴더) / "f<TAB>경로" (런처가 씀)
spotlight --update home         # 홈 색인 갱신 (external / all)
spotlight --status              # 색인 위치와 마지막 갱신 시각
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

생성되는 것(백업 불필요): `~/.cache/fuzzel-spotlight/` (색인, 잠금 파일)

## 알려진 한계

- 시스템 색인은 하루 한 번 갱신이라, `/usr` 등에 오늘 설치된 파일은 내일 나옵니다.

## 왜 이렇게 만들었나 (설계 메모)

- 런처에 파일 전체를 넘기는 방식(초기 fuzzel 버전)은 12.6만 개에서 0.5~1초 지연
  → 파일은 요청 시에만 색인에서 검색.
- 매번 `find`/`fd`로 훑는 방식은 로컬에선 0.2~0.6초지만 NTFS/NFS/SMB에서 느림
  → 색인(plocate) 사용. 검색은 디스크를 건드리지 않음.
- Vicinae(자체 색인)는 한글 파일명 검색이 안 됐고 상주 메모리 ~440MB.
  rofi는 한글 입력이 사실상 안 됨.
