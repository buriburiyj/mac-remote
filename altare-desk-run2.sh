#!/usr/bin/env bash
# Altare 샌드박스(proot, systemd 없음)용 데스크톱 런처 v2
# Xvnc(tigervnc)가 X 서버와 VNC를 한 프로세스로 제공 → x11vnc 없이 안정적으로 붙는다.
# 구성: Xvnc(:1, 5900) → xfce4-session → websockify/noVNC(6080)
export DISPLAY=:1
LOGD=/root/desk-logs
mkdir -p "$LOGD"

if ! pgrep -f "Xvnc :1" >/dev/null; then
  pkill -f "Xvfb :1" 2>/dev/null
  nohup Xvnc :1 -geometry 1280x800 -depth 24 -rfbport 5900 -localhost=1 \
    -SecurityTypes None -AlwaysShared >>"$LOGD/xvnc.log" 2>&1 &
  sleep 3
fi

if ! pgrep -f "xfce4-session" >/dev/null; then
  nohup dbus-launch --exit-with-session xfce4-session >>"$LOGD/xfce.log" 2>&1 &
  sleep 4
fi

if ! pgrep -f websockify >/dev/null; then
  nohup websockify --web=/usr/share/novnc 6080 127.0.0.1:5900 >>"$LOGD/novnc.log" 2>&1 &
  sleep 2
fi

echo "--- 프로세스"
pgrep -af "Xvnc|xfce4-session|websockify" | cut -c1-70
echo "--- 로컬 확인"
curl -s -o /dev/null -w "novnc_http=%{http_code}\n" http://127.0.0.1:6080/vnc.html
