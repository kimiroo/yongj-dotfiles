# udev 규칙

- `rules.d/90-desktop-baseline-dgpu-pm.rules`: 안 쓰는 **Intel 외장 GPU(Arc)를 자동 절전**(D3cold)시킴. i915는
  외장 GPU 자동 절전을 기본으로 꺼 둠(`power/control = on`, 항상 켜짐). 노트북(950XEE, Arc A350M, 화면은 내장
  Iris Xe)에서 배터리 소모 약 15W → 7W(12-08). 내장 GPU(00:02.0)는 건드리지 않음. Intel 외장 GPU 없는 기계엔 무해

## 설치 (저장소 폴더에서)

```sh
cd ~/.config/desktop-baseline
sudo install -D -m 644 -t /etc/udev/rules.d system/etc/udev/rules.d/90-desktop-baseline-dgpu-pm.rules
sudo udevadm control --reload && sudo udevadm trigger -s pci -c bind   # 또는 재부팅
```

확인: `cat /sys/bus/pci/devices/0000:04:00.0/power/{control,runtime_status}` → `auto`, `suspended`
(주소는 `lspci | grep -i dg2`). 화면 깨짐·멈춤이 생기면 파일을 지우고 재부팅
