# caffeine — 잠들지 않게 (mugcup의 리눅스판)

Windows용 mugcup(https://github.com/kimiroo/mugcup)을 참고한 간소판. 추가 패키지 없음.

- **바** 컵 아이콘: 꺼짐 = 흐림, 켜짐 = 파랑 + 남은 시간(`42m`, 무기한은 `∞`)
  - 좌클릭: 패널(무기한 / 프리셋 / 직접 입력 `1h30m`·`18:00` / 화면도 켜두기 / 끄기)
  - 우클릭: `config.json`의 `right_click` — `toggle`(꺼짐↔무기한, 기본) 또는 `cycle`(프리셋 순환)
- **런처**(Super+Space): `Caffeine` = 꺼짐↔무기한 토글
- **CLI**: `~/.config/caffeine/caffeine help`
  (`start 30m`, `start until 18:00`, `start indefinite`, `start preset 1`, `stop`, `status`, `display off` …)

## 동작
- 켜져 있는 동안 작은 상주 프로세스가 logind 대기 억제(`systemd-inhibit --what=idle`)를 잡고,
  시간이 다 되면 스스로 끔(알림 표시).
- **화면도 켜두기**(기본 켬): swayidle의 잠금·모니터 끄기 명령 앞에 `caffeine held ||`가 붙어 있어
  켜진 동안은 건너뜀. 타이머가 끝나면 swayidle을 재시작해 그때부터 평소 카운트(10분 뒤 잠금) 재개.
  끄면 잠금·화면 끄기는 평소대로(시스템 대기만 막음).
- 절전 버튼(전원 메뉴)은 그대로 작동함(직접 누른 절전은 막지 않음).

## 파일
- `config.json`: 프리셋 목록, 화면 켜두기 기본값, 우클릭 동작 (저장소에서 관리)
- `$XDG_STATE_HOME/caffeine/settings.json`: 패널에서 바꾼 "화면도 켜두기" (저장소 밖)
- `$XDG_RUNTIME_DIR/caffeine.json`: 현재 상태 (로그아웃하면 사라짐 = 다시 꺼짐)
