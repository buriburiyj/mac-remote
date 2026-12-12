#!/usr/bin/env bash
# Altare 샌드박스용 데스크톱 런처 v5 — macOS 느낌
#   · Xvnc(VncAuth, 비밀번호 필수) + openbox(맥풍 테마) + 상단 메뉴바(tint2) + 하단 독(tint2)
#   · 배경화면 그라데이션, 한국어 라벨/폰트, noVNC(websockify)
# 비밀번호 파일이 없으면 데스크톱을 띄우지 않는다(열린 채로 노출되는 것을 막기 위해).
set -u
# 동시 실행 방지
exec 9>/tmp/desk-run.lock
flock -w 60 9 || exit 0
export DISPLAY=:1
if locale -a 2>/dev/null | grep -qi "^ko_KR"; then export LANG=ko_KR.UTF-8; else export LANG=C.UTF-8; fi
LOGD=/root/desk-logs
ASSETS=/root/desk-assets
BASE=https://raw.githubusercontent.com/buriburiyj/mac-remote/crd-host/assets
GEOM="${DESK_GEOM:-1280x800}"
mkdir -p "$LOGD" "$ASSETS" /root/.config/tint2 /root/.config/openbox /root/.themes/mac/openbox-3 \
         /root/.local/share/applications /root/.config/gtk-3.0 /root/.config/xfce4/terminal

# ---------- 0) 자산(배경화면·아이콘) 확보 ----------
for f in wall.png icon-terminal.png icon-files.png icon-notes.png icon-sysinfo.png icon-menu.png icon-power.png; do
  [ -s "$ASSETS/$f" ] || curl -fsSL "$BASE/$f" -o "$ASSETS/$f" 2>/dev/null
done

# ---------- 1) VNC 서버 (비밀번호 없으면 시작하지 않음) ----------
if [ ! -s /root/.vnc/passwd ]; then
  echo "$(date '+%F %T') [중단] VNC 비밀번호 파일이 없어 데스크톱을 띄우지 않았습니다." >>"$LOGD/run5.log"
  pkill -f "websockify" 2>/dev/null
  exit 1
fi
chmod 600 /root/.vnc/passwd

if ! pgrep -f "Xvnc :1 .*PasswordFile /root/.vnc/passwd" >/dev/null; then
  pkill -f "Xvnc :1" 2>/dev/null
  sleep 1
  setsid Xvnc :1 -geometry "$GEOM" -depth 24 -rfbport 5900 -localhost=1 -AlwaysShared \
    -desktop "예준의 리눅스 PC" \
    -SecurityTypes VncAuth -PasswordFile /root/.vnc/passwd >>"$LOGD/xvnc.log" 2>&1 &
  sleep 3
fi

# ---------- 2) 배경화면 + 한국어 폰트/GTK ----------
set_wall () {
  if [ -s "$ASSETS/wall.png" ]; then
    feh --bg-fill "$ASSETS/wall.png" >/dev/null 2>&1 || xsetroot -solid "#1e2333"
  else
    xsetroot -solid "#1e2333"
  fi
}
set_wall
# noVNC '원격 크기 조절'로 해상도가 바뀌면 배경을 다시 칠한다
if [ ! -s /tmp/desk-wallwatch.pid ] || ! kill -0 "$(cat /tmp/desk-wallwatch.pid)" 2>/dev/null; then
  setsid bash -c 'last=""; while :; do cur=$(xrandr 2>/dev/null | grep -m1 "\*" | awk "{print \$1}"); if [ "$cur" != "$last" ]; then feh --bg-fill '"$ASSETS"'/wall.png >/dev/null 2>&1 || xsetroot -solid "#1e2333"; last="$cur"; fi; sleep 5; done' >>"$LOGD/wall.log" 2>&1 &
  echo $! > /tmp/desk-wallwatch.pid
fi

cat >/root/.config/gtk-3.0/settings.ini <<'INI'
[Settings]
gtk-font-name=Noto Sans CJK KR 11
gtk-theme-name=Adwaita
gtk-icon-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-enable-animations=0
INI
cat >/root/.gtkrc-2.0 <<'INI'
gtk-font-name="Noto Sans CJK KR 11"
gtk-theme-name="Adwaita"
gtk-icon-theme-name="Adwaita"
INI

# ---------- 3) openbox 테마 (맥 느낌: 밝은 회색 타이틀바, 왼쪽 닫기/최소화/최대화) ----------
cat >/root/.themes/mac/openbox-3/themerc <<'RC'
# 맥 느낌의 조용한 밝은 타이틀바
border.width: 1
padding.width: 6
padding.height: 5
window.handle.width: 0
window.client.padding.width: 0

window.active.title.bg: flat solid
window.active.title.bg.color: #ececed
window.active.title.bg.colorTo: #ececed
window.active.border.color: #c9c9cf
window.active.label.text.color: #26262b
window.active.label.text.font: Noto Sans CJK KR Medium 10
window.active.handle.bg: flat solid
window.active.handle.bg.color: #ececed
window.active.grip.bg: flat solid
window.active.grip.bg.color: #ececed
window.active.button.unpressed.image.color: #4a4a52
window.active.button.hover.bg: flat solid
window.active.button.hover.bg.color: #dcdce2
window.active.button.hover.image.color: #1c1c20
window.active.button.pressed.bg: flat solid
window.active.button.pressed.bg.color: #cfcfd6

window.inactive.title.bg: flat solid
window.inactive.title.bg.color: #f4f4f5
window.inactive.border.color: #d8d8dd
window.inactive.label.text.color: #8a8a93
window.inactive.label.text.font: Noto Sans CJK KR 10
window.inactive.handle.bg: flat solid
window.inactive.handle.bg.color: #f4f4f5
window.inactive.grip.bg: flat solid
window.inactive.grip.bg.color: #f4f4f5
window.inactive.button.unpressed.image.color: #a3a3ab

window.label.text.justify: left

menu.items.bg: flat solid
menu.items.bg.color: #f7f7f8
menu.items.text.color: #1f1f24
menu.items.disabled.text.color: #9a9aa2
menu.items.active.bg: flat solid
menu.items.active.bg.color: #2f6fec
menu.items.active.text.color: #ffffff
menu.separator.color: #d9d9e0
menu.border.color: #cfcfd6
menu.title.bg: flat solid
menu.title.bg.color: #ececed
menu.title.text.color: #4b4b52
menu.title.text.font: Noto Sans CJK KR Medium 9

osd.bg: flat solid
osd.bg.color: #1b1b20
osd.label.text.color: #f0f0f4
osd.border.color: #3a3a44
RC

cat >/root/.config/openbox/menu.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_menu xmlns="http://openbox.org/3.4/menu">
<menu id="root-menu" label="메뉴">
  <item label="터미널 열기">
    <action name="Execute"><command>xfce4-terminal --title=터미널</command></action>
  </item>
  <item label="내 파일 열기">
    <action name="Execute"><command>pcmanfm /root</command></action>
  </item>
  <item label="메모장 열기">
    <action name="Execute"><command>mousepad</command></action>
  </item>
  <item label="시스템 정보 (CPU·메모리)">
    <action name="Execute"><command>xfce4-terminal --title=시스템\ 정보 -e htop</command></action>
  </item>
  <separator/>
  <item label="창 닫기">
    <action name="Execute"><command>xdotool key --clearmodifiers alt+F4</command></action>
  </item>
  <item label="화면 새로 고침 (데스크톱 다시 켜기)">
    <action name="Execute"><command>bash /root/desk-run5.sh</command></action>
  </item>
  <item label="지금 주소 보기">
    <action name="Execute"><command>xfce4-terminal --title=주소 -e sh -c "cat /root/desk-url.txt; echo; echo '이 주소를 폰 브라우저에 붙여넣으면 여기로 옵니다.'; sleep 60"</command></action>
  </item>
</menu>
</openbox_menu>
XML

cat >/root/.config/openbox/rc.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/3.4/rc">
  <resistance><strength>10</strength><screen_edge_strength>20</screen_edge_strength></resistance>
  <focus><focusNew>yes</focusNew><followMouse>no</followMouse><focusLast>yes</focusLast></focus>
  <placement><policy>Smart</policy><center>yes</center></placement>
  <theme>
    <name>mac</name>
    <titleLayout>LCIM</titleLayout>
    <font place="ActiveWindow"><name>Noto Sans CJK KR Medium</name><size>10</size></font>
    <font place="InactiveWindow"><name>Noto Sans CJK KR</name><size>10</size></font>
    <font place="MenuHeader"><name>Noto Sans CJK KR Medium</name><size>9</size></font>
    <font place="MenuItem"><name>Noto Sans CJK KR</name><size>10</size></font>
  </theme>
  <menu><file>menu.xml</file></menu>
  <desktops><number>1</number><firstdesk>1</firstdesk><names><name>바탕화면</name></names></desktops>
  <keyboard>
    <keybind key="Super_L"><action name="ShowMenu"><menu>root-menu</menu></action></keybind>
    <keybind key="W-space"><action name="ShowMenu"><menu>root-menu</menu></action></keybind>
    <keybind key="A-F4"><action name="Close"/></keybind>
    <keybind key="A-Tab"><action name="NextWindow"><dialog>none</dialog></action></keybind>
    <keybind key="A-Return"><action name="Execute"><command>xfce4-terminal --title=터미널</command></action></keybind>
  </keyboard>
  <mouse>
    <context name="Root">
      <mousebind button="Right" action="Press"><action name="ShowMenu"><menu>root-menu</menu></action></mousebind>
    </context>
    <context name="Titlebar">
      <mousebind button="Left" action="Drag"><action name="Move"/></mousebind>
      <mousebind button="Left" action="DoubleClick"><action name="ToggleMaximize"/></mousebind>
    </context>
  </mouse>
</openbox_config>
XML

# ---------- 4) 앱 런처(.desktop) — 한국어 이름 + 직접 만든 아이콘 ----------
mk_desktop () {
  cat >"/root/.local/share/applications/$1.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=$2
Comment=$3
Exec=$4
Icon=$ASSETS/$5
Terminal=false
Categories=Utility;
EOF
}
mk_desktop desk-terminal "터미널" "명령어를 입력하는 창" "xfce4-terminal --title=터미널" icon-terminal.png
mk_desktop desk-files    "내 파일"    "폴더와 파일 보기"     "pcmanfm /root"                icon-files.png
mk_desktop desk-notes    "메모장"     "간단한 메모"          "mousepad"                     icon-notes.png
mk_desktop desk-sysinfo  "시스템 정보" "CPU·메모리 사용량"    "xfce4-terminal --title=시스템_정보 -e htop" icon-sysinfo.png
mk_desktop desk-menu     "메뉴"       "앱 메뉴 열기"         "sh -c 'xdotool key --clearmodifiers super'" icon-menu.png
mk_desktop desk-refresh  "새로 고침"  "데스크톱 다시 켜기"   "bash /root/desk-run5.sh"      icon-power.png

# ---------- 5) 창 관리자 + 상단 메뉴바 + 하단 독 ----------
if ! pgrep -x openbox >/dev/null; then
  pkill -f xfce4-session 2>/dev/null
  setsid openbox >>"$LOGD/openbox.log" 2>&1 &
  sleep 2
fi
openbox --reconfigure >/dev/null 2>&1

cat >/root/.config/tint2/toprc <<'RC'
# 위쪽 메뉴바 — 왼쪽: 메뉴 / 가운데: 열린 창 / 오른쪽: 상태 + 시계
panel_monitor = all
panel_position = top center horizontal
panel_items = LTEC
panel_size = 100% 30
panel_margin = 0 0
panel_padding = 4 0 4
panel_background_id = 0
wm_menu = 0
panel_dock = 0
panel_layer = top
strut_policy = follow_size
panel_window_name = sangdan

taskbar_mode = single_desktop
taskbar_padding = 6 3 6
taskbar_background_id = 0
taskbar_name = 0
task_icon = 1
task_text = 1
task_maximum_size = 190 26
task_padding = 5 2
task_font = Noto Sans CJK KR 9
task_font_color = #dfe2ea 100
task_active_font_color = #ffffff 100
task_background_id = 0
task_active_background_id = 0
task_icon_asb = 100 0 0

launcher_padding = 4 2 4
launcher_background_id = 0
launcher_icon_size = 20
launcher_icon_asb = 100 0 0
launcher_item_app = /root/.local/share/applications/desk-menu.desktop

execp = new
execp_command = /root/desk-status.sh
execp_interval = 20
execp_has_icon = 0
execp_cache_icon = 0
execp_font = Noto Sans CJK KR 9
execp_font_color = #b9bfcc 100
execp_markup = 1
execp_background_id = 0
execp_centered = 0
execp_icon_w = 0

time1_format = %H:%M
time1_font = Noto Sans CJK KR Bold 10
clock_font_color = #ffffff 100
clock_padding = 8 2 8
clock_background_id = 0

#-----Backgrounds
background_color = #16171d 92
border_color = #ffffff 0
rounded = 0
border_width = 0
background_color = #ffffff 0
RC

cat >/root/.config/tint2/dockrc <<'RC'
# 아래쪽 독 — 크게, 화면 가운데
panel_monitor = all
panel_position = bottom center horizontal
panel_items = L
panel_size = 330 80
panel_margin = 0 12
panel_padding = 8 6 8
panel_background_id = 0
panel_layer = top
strut_policy = follow_size
panel_window_name = dok

launcher_padding = 8 8 8
launcher_background_id = 0
launcher_icon_size = 52
launcher_icon_asb = 100 0 0
launcher_icon_theme = Adwaita
launcher_item_app = /root/.local/share/applications/desk-terminal.desktop
launcher_item_app = /root/.local/share/applications/desk-files.desktop
launcher_item_app = /root/.local/share/applications/desk-notes.desktop
launcher_item_app = /root/.local/share/applications/desk-sysinfo.desktop

#-----Backgrounds
background_color = #101118 78
border_color = #ffffff 26
rounded = 1
border_width = 1
RC

# 상태 표시 스크립트 (상단바 오른쪽 문구)
cat >/root/desk-status.sh <<'SH'
#!/bin/sh
# 상단바 오른쪽에 표시할 짧은 상태 문구
if pgrep -f "websockify --web" >/dev/null 2>&1; then net="연결됨"; else net="꺼짐"; fi
mem=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d", (t-a)*100/t}' /proc/meminfo 2>/dev/null)
echo "리눅스 PC · 화면 ${net} · 메모리 ${mem:-0}%"
SH
chmod +x /root/desk-status.sh

# 설정이 그대로면 다시 띄우지 않는다(15분마다 깜빡임 방지)
restart_tint2 () {
  name=$1; cfg=$2; hash=/tmp/desk-tint2-$1.hash
  new=$(md5sum "$cfg" | cut -d' ' -f1)
  if pgrep -f "tint2 -c $cfg" >/dev/null && [ "$(cat "$hash" 2>/dev/null)" = "$new" ]; then return 0; fi
  pkill -f "tint2 -c $cfg" 2>/dev/null
  sleep 1
  setsid tint2 -c "$cfg" >>"$LOGD/tint2-$name.log" 2>&1 &
  echo "$new" >"$hash"
  sleep 1
}
restart_tint2 top /root/.config/tint2/toprc
restart_tint2 dock /root/.config/tint2/dockrc

# ---------- 6) 기본 창: 터미널 하나 ----------
if ! pgrep -x xfce4-terminal >/dev/null; then
  setsid xfce4-terminal --title=터미널 --maximize \
    --font="Noto Sans Mono CJK KR 12" \
    --color-bg="#1b1c22" --color-text="#e6e8ee" >>"$LOGD/term.log" 2>&1 &
  sleep 2
  # 색 옵션을 모르는 버전이면 옵션 없이 다시
  pgrep -x xfce4-terminal >/dev/null || setsid xfce4-terminal --title=터미널 --maximize --font="Noto Sans Mono CJK KR 12" >>"$LOGD/term.log" 2>&1 &
  sleep 1
fi

# ---------- 7) noVNC ----------
if ! pgrep -f "websockify --web" >/dev/null; then
  setsid websockify --web=/usr/share/novnc 6080 127.0.0.1:5900 >>"$LOGD/novnc.log" 2>&1 &
  sleep 2
fi

# ---------- 8) 첫 화면 안내문 + 새 셀에서 자동 실행 ----------
cat >/root/.desk-welcome <<'W'

  안녕 예준! 여기는 클라우드 리눅스 PC(Altare)야.
  ────────────────────────────────────────────
   · 아래 독 :  터미널 · 내 파일 · 메모장 · 시스템 정보
   · 위쪽 바 :  왼쪽 [메뉴] 단추, 오른쪽 시계·상태
   · 화면 빈 곳을 길게 누르면 메뉴가 떠 (창 닫기 · 화면 새로 고침)
   · 폰에서는 두 손가락으로 벌리면 글씨가 커져

W
if ! grep -q 'desk-welcome' /root/.bashrc 2>/dev/null; then
  printf '[ -f /root/.desk-welcome ] && [ -n "$PS1" ] && cat /root/.desk-welcome\n' >>/root/.bashrc
fi
# 예전(run4) 자동 실행 줄을 지우고 run5 로 교체
if grep -q 'desk-run4' /root/.bashrc 2>/dev/null; then
  grep -v 'desk-run4' /root/.bashrc >/tmp/bc && mv /tmp/bc /root/.bashrc
fi
if ! grep -q '^setsid bash /root/desk-run5.sh.*desk-autostart' /root/.bashrc 2>/dev/null; then
  grep -v 'desk-autostart' /root/.bashrc >/tmp/bc 2>/dev/null || true
  printf 'setsid bash /root/desk-run5.sh >/dev/null 2>&1 & # desk-autostart\n' | cat - /tmp/bc >/root/.bashrc
fi

echo "--- 프로세스"
pgrep -af "Xvnc|openbox|tint2|websockify|xfce4-terminal" | cut -c1-70
echo "--- 확인"
curl -s -o /dev/null -w "novnc_http=%{http_code}\n" http://127.0.0.1:6080/vnc.html
