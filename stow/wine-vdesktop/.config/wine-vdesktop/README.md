# wine-vdesktop

Steam(Proton) 게임을 **Wine 가상 데스크톱** 안에서 실행하게 켜고 끄는 스크립트. 크기는 주 모니터에 맞춤.

## 왜
Mango에서는 마우스를 다른 창에 올리기만 해도 포커스가 넘어감(태그 이동, 다른 모니터 클릭도).
어떤 게임(블루 아카이브)은 포커스를 잃으면 멈췄다가, 돌아오면 로딩바를 띄움.
가상 데스크톱에서는 게임이 Wine 창 하나 안에 들어가서, 그 창이 포커스를 잃어도 게임은 모름.
gamescope로도 되지만 그 안에서는 한글 입력(fcitx5)이 안 됨. 이 방법은 한글 입력이 그대로 됨(12-07 확인).

## 사용
```sh
~/.config/wine-vdesktop/wine-vdesktop                 # 설치된 게임 목록에서 번호로 고름 → 켜기 (켜져 있으면 크기 맞추기 / 끄기)
~/.config/wine-vdesktop/wine-vdesktop list            # 게임 목록과 상태
~/.config/wine-vdesktop/wine-vdesktop on 3557620      # 켜기(주 모니터 크기), 크기 지정: on 3557620 1920x1080
~/.config/wine-vdesktop/wine-vdesktop off 3557620     # 끄기
```
- 게임은 꺼져 있어야 함(Wine이 끝날 때 설정 파일을 다시 씀). 실행 중이면 스크립트가 거부함.
- 주 모니터: `~/.config/kanshi/primary`(stow/kanshi), 없으면 가장 큰 모니터. 모니터를 바꾸면 다시 실행해서 크기 맞추기.
- 필요한 것: `wlr-randr`.

## 하는 일
게임의 Wine 설정 파일 `<Steam 라이브러리>/steamapps/compatdata/<appid>/pfx/user.reg`에 아래를 넣거나 지움.
손으로 해도 같음:
```
[Software\\Wine\\Explorer]
"Desktop"="Default"

[Software\\Wine\\Explorer\\Desktops]
"Default"="2560x1440"
```
끄면 이 값만 지움(다른 설정은 그대로). 완전히 처음으로: Steam에서 그 게임의 compatdata 폴더를 지우면 다시 만들어짐.

## 설치
```sh
stow -d ~/.config/desktop-baseline/stow -t ~ wine-vdesktop
```
