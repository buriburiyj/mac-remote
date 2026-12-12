#!/usr/bin/env bash
# Altare 샌드박스(proot, systemd 없음)용 XFCE 원격 데스크톱 런처 — 수동 프로세스로 띄운다
# Xvfb(:1) → xfce4-session → x11vnc(5900) → noVNC/websockify(6080)
export DISPLAY=:1
LOGD=/root/desk-logs
mkdir -p "$LOGD"

if ! pgrep -f "Xvfb :1" >/dev/null; then
  nohup Xvfb :1 -screen 0 1280x800x24 -ac +extension GLX +render -noreset >>"$LOGD/xvfb.log" 2>&1 &
  sleep 3
fi

if ! pgrep -f "xfce4-session" >/dev/null; then
  nohup dbus-launch --exit-with-session xfce4-session >>"$LOGD/xfce.log" 2>&1 &
  sleep 4
fi

if ! pgrep -f x11vnc >/dev/null; then
  nohup x11vnc -display :1 -rfbport 5900 -forever -shared -localhost -noxdamage >>"$LOGD/x11vnc.log" 2>&1 &
  sleep 2
fi

if ! pgrep -f websockify >/dev/null; then
  nohup websockify --web=/usr/share/novnc 6080 127.0.0.1:5900 >>"$LOGD/novnc.log" 2>&1 &
  sleep 2
fi

echo "--- 프로세스"
pgrep -af "Xvfb|x11vnc|websockify|xfce4-session" | cut -c1-90
echo "--- 로컬 확인"
curl -s -o /dev/null -w "novnc_http=%{http_code}\n" http://127.0.0.1:6080/vnc.html
