# kanshi — 모니터 배치 자동 적용

연결된 **모니터 조합**마다 배치(위치·배율·해상도·회전)를 저장해 두고, 같은 조합이 연결되면 자동 적용.
모니터를 꽂고 뽑을 때, 절전에서 깨어날 때(모니터가 사라졌다 다시 붙음), 로그인할 때 다시 맞춰 줌.

## 쓰는 법
1. **wdisplays**(앱 메뉴 → 설정)로 모니터를 끌어서 배치, 배율 등 조정 → 적용
2. **monitor-save**(앱 메뉴 → 설정 → "모니터 배치 저장", 또는 `~/.config/kanshi/monitor-save [이름]`)
   → 지금 배치가 `config`에 현재 모니터 조합의 프로필로 저장되고 바로 다시 읽힘
3. 끝. 같은 조합이 연결되면 그 배치로 자동 적용. 노트북이면 "노트북만", "집", "회사"처럼 조합마다 한 번씩 저장.

4. (로그인 화면에도) `~/.config/kanshi/monitor-system [포트]` → 나온 sudo 명령 두 줄 실행.
   로그인 화면(greetd)이 `/etc/greetd/kanshi.conf`로 같은 배치를 쓰고, 시계·비밀번호 칸은 주 모니터에.
   포트를 주면(`monitor-system DP-1`) 그 모니터를 주 모니터로 `primary`에 저장("제조사 모델 일련번호").
   주 모니터가 없거나 연결 안 됐으면 노트북 내장 화면 → 가장 큰 모니터. 지금: DP-1(LG ULTRAGEAR)

- 모니터는 포트 이름(DP-1) 대신 "제조사 모델 일련번호"로 구분 → 다른 포트에 꽂아도 같은 모니터로 인식.
- 같은 조합의 프로필은 새로 저장할 때 교체됨. `config`는 손으로 고쳐도 됨(`man 5 kanshi`).
- **게임(X11 앱)도 주 모니터에**: XWayland는 주 모니터를 따로 가짐(Mango가 안 정해 DP-2였음 → 블루아카이브가 작은
  모니터에 뜸). 프로필마다 `exec … xwayland-primary`가 `primary`의 모니터를 XWayland 주 모니터로(`xrandr --primary`), `exec … scratchpad-fix`(Mango 모듈)가 모니터가 빠졌다 붙을 때 Mango가 잃어버린 드롭다운 터미널을 닫음.
  monitor-save가 이 줄을 자동으로 넣음. 확인: `xrandr --listmonitors`에서 `*`가 붙은 쪽
- kanshi는 Mango 시작 시 실행(`exec_once=kanshi`). 설정을 고친 뒤 즉시 적용: `kanshictl reload`.

## 의존성
kanshi, wlr-randr, wdisplays, xrandr (모두 Fedora 공식 저장소), python3
