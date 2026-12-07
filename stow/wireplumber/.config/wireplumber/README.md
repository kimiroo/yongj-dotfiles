# wireplumber — 소리 장치 잠들지 않게

`wireplumber.conf.d/51-no-suspend.conf`: 모든 ALSA 출력(`alsa_output.*`)의 `session.suspend-timeout-seconds = 0`.

- 왜: WirePlumber는 출력이 5초 조용하면 장치를 멈춤(suspend). 모니터 스피커(HDMI/DP, LG ULTRAGEAR)는 다시 깨는 데
  0.x초가 걸려, 그동안 나온 소리가 사라짐 → 10초쯤 조용한 뒤 오는 알림 "댕"은 반만, "삐 삐"(0.19초)는 아예 안 들렸음.
  연달아 보내면 둘 다 들림(장치가 깨어 있어서). 2026-12-07.
- 대가: 소리가 없어도 출력이 계속 열려 있음(무음 전송). 전력 차이는 무시할 만함.
- 적용: `systemctl --user restart wireplumber` (잠깐 소리가 끊김). 확인: `wpctl inspect <싱크 id> | grep suspend`
- 되돌리기: 이 파일을 지우고(`stow -D wireplumber`) 같은 재시작.
