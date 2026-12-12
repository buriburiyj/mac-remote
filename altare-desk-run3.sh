#!/usr/bin/env bash
# Altare 샌드박스용 데스크톱 런처 v3 — Xvnc + openbox + noVNC (proot에서 안정적인 최소 구성)
export DISPLAY=:1
LOGD=/root/desk-logs
mkdir -p "$LOGD"

if ! pgrep -f "Xvnc :1" >/dev/null; then
  pkill -f "Xvfb :1" 2>/dev/null
  nohup Xvnc :1 -geometry 1280x800 -depth 24 -rfbport 5900 -localhost=1 \
    -SecurityTypes None -AlwaysShared >>"$LOGD/xvnc.log" 2>&1 &
  sleep 3
fi

if ! pgrep -x openbox >/dev/null; then
  pkill -f xfce4-session 2>/dev/null
  mkdir -p /root/.config/openbox
  cat >/root/.config/openbox/menu.xml <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<openbox_menu>
<menu id="root-menu" label="Openbox">
  <item label="Terminal"><action name="Execute"><command>xfce4-terminal</command></action></item>
  <item label="Chrome"><action name="Execute"><command>google-chrome --no-sandbox --no-first-run --disable-gpu</command></action></item>
  <item label="Files"><action name="Execute"><command>pcmanfm</command></action></item>
  <separator/>
  <item label="Reconfigure"><action name="Reconfigure"/></item>
</menu>
</openbox_menu>
XML
  nohup openbox >>"$LOGD/openbox.log" 2>&1 &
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
pgrep -af "Xvnc|openbox|websockify|xfce4-terminal" | cut -c1-64
echo "--- 로컬 확인"
curl -s -o /dev/null -w "novnc_http=%{http_code}\n" http://127.0.0.1:6080/vnc.html
