#!/bin/sh
# fuzzel-spotlight 제거: 타이머 중지/해제, 캐시(색인) 삭제. 이 폴더 자체는 남깁니다.
set -u
systemctl --user disable --now fuzzel-spotlight-home.timer fuzzel-spotlight-external.timer 2>/dev/null
for u in fuzzel-spotlight-home.service fuzzel-spotlight-home.timer \
         fuzzel-spotlight-external.service fuzzel-spotlight-external.timer; do
    rm -f "$HOME/.config/systemd/user/$u"
done
systemctl --user daemon-reload
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/fuzzel-spotlight"
echo "제거 완료. 컴포지터 단축키 줄은 직접 지우세요."
