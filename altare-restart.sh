#!/usr/bin/env bash
# 데스크톱을 깨끗이 다시 켜고, 각 단계 결과를 공개 읽기용 파일에 남긴다.
export DISPLAY=:1
export LANG=C.UTF-8
R=/usr/share/novnc/r.txt
: >"$R"
say () { echo "$(date '+%T') $*" >>"$R"; }

pkill -x tint2 2>/dev/null
pkill -x xfce4-terminal 2>/dev/null
pkill -x openbox 2>/dev/null
sleep 2
say "killed: tint2=$(pgrep -c -x tint2) term=$(pgrep -c -x xfce4-terminal) ob=$(pgrep -c -x openbox)"

setsid openbox >>/root/desk-logs/openbox.log 2>&1 &
sleep 3
say "openbox=$(pgrep -c -x openbox)"

setsid tint2 -c /root/.config/tint2/toprc >>/root/desk-logs/tint2-top.log 2>&1 &
sleep 3
say "after top: tint2=$(pgrep -c -x tint2) $(tail -1 /root/desk-logs/tint2-top.log | cut -c1-60)"

setsid tint2 -c /root/.config/tint2/dockrc >>/root/desk-logs/tint2-dock.log 2>&1 &
sleep 3
say "after dock: tint2=$(pgrep -c -x tint2) $(tail -1 /root/desk-logs/tint2-dock.log | cut -c1-60)"

setsid xfce4-terminal --title=터미널 --font="Noto Sans Mono CJK KR 12" >>/root/desk-logs/term.log 2>&1 &
sleep 3
say "term=$(pgrep -c -x xfce4-terminal)"

feh --bg-fill /root/desk-assets/wall.png >/dev/null 2>&1 || xsetroot -solid "#1e2333"

say "windows:"
if command -v xwininfo >/dev/null 2>&1; then
  xwininfo -root -tree 2>/dev/null | grep -E "tint2|xfce4|openbox|menu" | sed 's/^/   /' >>"$R"
else
  say "   (xwininfo 없음)"
fi
say "size: $(xrandr | grep -m1 '\*' | awk '{print $1}')"
chmod 644 "$R"
