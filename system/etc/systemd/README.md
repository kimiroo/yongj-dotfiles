# systemd (system) — 전원 버튼·절전 방식, akmods 알림

- `logind.conf.d/90-desktop-baseline.conf`: **전원 버튼 = 절전**(기본은 끄기, 12-08 노트북). 길게 누르기(약 4초)는
  펌웨어 강제 종료 그대로. 절전 직전 화면 잠금은 swayidle `before-sleep`(Quickshell 잠금 화면)
- 절전 방식은 커널 기본 **s2idle 그대로**. S3(`MemorySleepMode=deep`)는 이 노트북(950XEE)에서 **깨어나지 못함**
  (전원 버튼 무반응, 길게 눌러 강제 재부팅; 12-08). 펌웨어가 `supports S0 S3`라고 해도 믿지 말 것
- `system/akmods@.service.d/`, `system/akmods-notify-fail@.service`: NVIDIA 커널 모듈 빌드 실패 알림(NVIDIA 있을 때만)

## 설치 (저장소 폴더에서)

```sh
cd ~/.config/desktop-baseline
sudo install -D -m 644 -t /etc/systemd/logind.conf.d system/etc/systemd/logind.conf.d/90-desktop-baseline.conf
sudo systemctl kill -s HUP systemd-logind      # 전원 버튼 설정 다시 읽기(세션 안 끊김; 안 먹으면 재부팅).
```

확인: 전원 버튼 → 절전 → 깨운 뒤 `cat /sys/power/mem_sleep`이 `[s2idle] deep`,
`journalctl -b -u systemd-suspend | tail` 에 `Performing sleep operation 'suspend'...`
