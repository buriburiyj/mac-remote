#!/usr/bin/env bash
# 실제 toprc 에서 한 블록씩 빼 보며 세그폴트를 일으키는 조합을 찾는다.
export DISPLAY=:1
OUT=/usr/share/novnc/diag5.txt
: > "$OUT"
cp /root/.config/tint2/toprc /tmp/base.rc

t () {
  name=$1; pat=$2
  grep -v -E "$pat" /tmp/base.rc >"/tmp/d5-$name.rc"
  tint2 -c "/tmp/d5-$name.rc" >"/tmp/d5-$name.log" 2>&1 &
  pid=$!
  sleep 3
  if kill -0 "$pid" 2>/dev/null; then echo "$name: ALIVE" >>"$OUT"; else echo "$name: DEAD" >>"$OUT"; fi
  kill "$pid" 2>/dev/null
  sleep 0.4
}

t asis        'ZZZZZ_NO_MATCH'
t noexecp     '^execp'
t notask      '^task|^taskbar'
t nolauncher  '^launcher'
t nockock     '^time1|^clock'
t nopanelopt  '^panel_layer|^strut_policy|^panel_window_name|^wm_menu|^panel_dock'
t nobg        '^background_color|^border_color|^rounded|^border_width'
t nopadding   '^panel_padding|^task_padding|^launcher_padding|^clock_padding'
chmod 644 "$OUT"
