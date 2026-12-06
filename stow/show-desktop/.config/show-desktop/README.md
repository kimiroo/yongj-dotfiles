# show-desktop — Super+D 바탕화면 보기 (윈도우 Win+D)

Mango에는 "창 전부 숨기기" 명령이 없어서 태그로 흉내 냄:
- 한 번 누르면 모든 모니터가 빈 태그(비어 있는 것 중 가장 큰 번호)로 이동 → 바탕화면이 보임
- 다시 누르면 각 모니터가 원래 보던 태그로 돌아감(포커스 모니터도 원래대로)
- 그 사이 다른 태그로 옮겼으면 다음 누름은 다시 "바탕화면 보기"로 시작
- 모든 태그에 창이 있는 모니터는 건드리지 않음

바인딩: Mango `bind=SUPER,d,spawn_shell,$HOME/.config/show-desktop/show-desktop`
상태 파일: `$XDG_RUNTIME_DIR/show-desktop.json` (로그아웃하면 사라짐)
