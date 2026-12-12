#!/usr/bin/env bash
# Altare 샌드박스용 데스크톱 런처 v4 — Xvnc + openbox + tint2 작업표시줄 + noVNC
export DISPLAY=:1
LOGD=/root/desk-logs
mkdir -p "$LOGD" /root/.config/tint2 /root/.config/openbox

if ! pgrep -f "Xvnc :1" >/dev/null; then
  pkill -f "Xvfb :1" 2>/dev/null
  nohup Xvnc :1 -geometry 1280x800 -depth 24 -rfbport 5900 -localhost=1 \
    -SecurityTypes None -AlwaysShared >>"$LOGD/xvnc.log" 2>&1 &
  sleep 3
fi

cat >/root/.config/openbox/menu.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_menu>
<menu id="root-menu" label="Openbox">
  <item label="Terminal"><action name="Execute"><command>xfce4-terminal</command></action></item>
  <item label="Files"><action name="Execute"><command>pcmanfm</command></action></item>
  <item label="Browser"><action name="Execute"><command>env WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1 epiphany-browser</command></action></item>
  <separator/>
  <item label="Reconfigure"><action name="Reconfigure"/></item>
</menu>
</openbox_menu>
XML

if ! pgrep -x openbox >/dev/null; then
  pkill -f xfce4-session 2>/dev/null
  nohup openbox >>"$LOGD/openbox.log" 2>&1 &
  sleep 2
fi

# 작업표시줄(tint2) — 앱 실행 버튼 + 창 목록 + 시계
cat >/root/.config/tint2/tint2rc <<'RC'
rounded = 0
border_width = 0
background_color = #101725 90
border_color = #000000 0

panel_monitor = all
panel_position = bottom center horizontal
panel_size = 100% 40
panel_margin = 0 0
panel_padding = 4 0 4
panel_background_id = 1
wm_menu = 0
panel_dock = 0
panel_layer = top
strut_policy = follow_size

taskbar_mode = single_desktop
taskbar_padding = 2 0 2
taskbar_background_id = 0
taskbar_name = 0

task_icon = 1
task_text = 1
task_maximum_size = 220 40
task_padding = 4 0
task_background_id = 0
task_active_background_id = 0

launcher_icon_theme = hicolor
launcher_padding = 4 0 4
launcher_background_id = 0
launcher_icon_size = 28
launcher_item_app = /usr/share/applications/xfce4-terminal.desktop
launcher_item_app = /usr/share/applications/pcmanfm.desktop

time1_format = %H:%M
time1_font = Noto Sans 10
clock_font_color = #ffffff 100
RC

if ! pgrep -x tint2 >/dev/null; then
  nohup tint2 -c /root/.config/tint2/tint2rc >>"$LOGD/tint2.log" 2>&1 &
  sleep 2
fi

if ! pgrep -x xfce4-terminal >/dev/null; then
  nohup xfce4-terminal --geometry=110x32 >>"$LOGD/term.log" 2>&1 &
  sleep 2
fi

if ! pgrep -f websockify >/dev/null; then
  nohup websockify --web=/usr/share/novnc 6080 127.0.0.1:5900 >>"$LOGD/novnc.log" 2>&1 &
  sleep 2
fi

echo "--- 프로세스"
pgrep -af "Xvnc|openbox|tint2|websockify|xfce4-terminal" | cut -c1-64
echo "--- 로컬 확인"
curl -s -o /dev/null -w "novnc_http=%{http_code}\n" http://127.0.0.1:6080/vnc.html
