# systemd (system) — 전원 버튼·절전 방식, akmods 알림

- `logind.conf.d/90-desktop-baseline.conf`: **전원 버튼 = 절전**(기본은 끄기, 12-08 노트북). 길게 누르기(약 4초)는
  펌웨어 강제 종료 그대로. 절전 직전 화면 잠금은 swayidle `before-sleep`(Quickshell 잠금 화면)
- `sleep.conf.d/90-desktop-baseline.conf`: **절전 = S3**(`MemorySleepMode=deep`, 메모리에만 전원). 커널 기본은
  s2idle(가벼운 대기, 배터리가 더 닳고 가방 안에서 깨어 뜨거워지는 노트북이 있음). `/sys/power/mem_sleep`에
  `deep`이 있어야 함(노트북: `[s2idle] deep`). 데스크톱에도 넣어도 됨(`deep`이 없으면 systemd가 알아서 다른 방식)
- `system/akmods@.service.d/`, `system/akmods-notify-fail@.service`: NVIDIA 커널 모듈 빌드 실패 알림(NVIDIA 있을 때만)

## 설치 (저장소 폴더에서)

```sh
cd ~/.config/desktop-baseline
sudo install -D -m 644 -t /etc/systemd/logind.conf.d system/etc/systemd/logind.conf.d/90-desktop-baseline.conf
sudo install -D -m 644 -t /etc/systemd/sleep.conf.d  system/etc/systemd/sleep.conf.d/90-desktop-baseline.conf
sudo systemctl kill -s HUP systemd-logind      # 전원 버튼 설정 다시 읽기(세션 안 끊김; 안 먹으면 재부팅). sleep.conf는 다음 절전부터
```

확인: 전원 버튼 → 절전 → 깨운 뒤 `cat /sys/power/mem_sleep`이 `s2idle [deep]`,
`journalctl -b -u systemd-suspend | tail` 에 `Performing sleep operation 'suspend'...`
