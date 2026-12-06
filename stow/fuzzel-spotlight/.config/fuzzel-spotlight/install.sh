#!/bin/sh
# fuzzel-spotlight 설치: 의존성 확인, systemd 사용자 타이머 연결/활성화, 첫 색인.
# 이 폴더가 ~/.config/fuzzel-spotlight 에 있어야 합니다(유닛 파일이 그 경로를 씀).
set -eu
DIR="$(cd "$(dirname "$0")" && pwd)"
[ "$DIR" = "$HOME/.config/fuzzel-spotlight" ] || {
    echo "이 폴더를 ~/.config/fuzzel-spotlight 에 두고 실행하세요 (현재: $DIR)" >&2; exit 1; }

missing=""
for c in python3 fuzzel plocate updatedb gio xdg-open; do
    command -v "$c" >/dev/null 2>&1 || missing="$missing $c"
done
python3 -c 'import tomllib' 2>/dev/null || missing="$missing python>=3.11"
[ -z "$missing" ] || { echo "필요한 프로그램이 없습니다:$missing (README 참고)" >&2; exit 1; }

chmod +x "$DIR/spotlight"
for u in "$DIR"/systemd/*.service "$DIR"/systemd/*.timer; do
    systemctl --user link "$u"
done
systemctl --user daemon-reload
systemctl --user enable --now fuzzel-spotlight-home.timer fuzzel-spotlight-external.timer

echo "첫 색인을 만드는 중..."
"$DIR/spotlight" --update all
"$DIR/spotlight" --status
echo
echo "완료. 컴포지터 단축키는 README의 '단축키' 절을 보고 추가하세요."
