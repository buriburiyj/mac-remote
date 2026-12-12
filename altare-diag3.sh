#!/usr/bin/env bash
# 상단바 설정 요소를 하나씩 켜 보며 tint2가 죽는 원인을 찾는다.
export DISPLAY=:1
OUT=/usr/share/novnc/diag3.txt
: > "$OUT"
base='panel_monitor = all
panel_position = bottom center horizontal
panel_size = 100% 30
panel_background_id = 0
background_color = #16171d 92'

run () {
  name=$1; shift
  printf '%s\n' "$base" "$@" >"/tmp/d3-$name.rc"
  tint2 -c "/tmp/d3-$name.rc" >"/tmp/d3-$name.log" 2>&1 &
  pid=$!
  sleep 3
  if kill -0 "$pid" 2>/dev/null; then echo "$name: ALIVE" >>"$OUT"; else echo "$name: DEAD" >>"$OUT"; fi
  tail -2 "/tmp/d3-$name.log" | sed 's/^/   | /' >>"$OUT"
  kill "$pid" 2>/dev/null
  sleep 0.4
}

run tc   'panel_items = TC'
run te   'panel_items = TE' 'execp_command = /root/desk-status.sh' 'execp_interval = 20'
run lt   'panel_items = LT' 'launcher_item_app = /root/.local/share/applications/desk-menu.desktop'
run tcf  'panel_items = TC' 'time1_format = %H:%M' 'time1_font = Noto Sans CJK KR Bold 10'
run tcf2 'panel_items = TC' 'time1_format = %H:%M' 'time1_font = Noto Sans CJK KR 10'
run lte  'panel_items = LTE' 'launcher_item_app = /root/.local/share/applications/desk-menu.desktop' 'execp_command = /root/desk-status.sh' 'execp_interval = 20'
run full 'panel_items = LTEC' 'launcher_item_app = /root/.local/share/applications/desk-menu.desktop' 'execp_command = /root/desk-status.sh' 'execp_interval = 20' 'time1_format = %H:%M'
chmod 644 "$OUT"
