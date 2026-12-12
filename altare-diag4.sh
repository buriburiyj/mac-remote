#!/usr/bin/env bash
# topc 설정을 한 덩어리씩 더해 가며 tint2 세그폴트 원인을 찾는다.
export DISPLAY=:1
OUT=/usr/share/novnc/diag4.txt
: > "$OUT"

run () { # $1=name, 나머지=설정줄들
  name=$1; shift
  printf 'panel_monitor = all\npanel_size = 100%% 30\n%s\n' "$*" >"/tmp/d4-$name.rc"
  tint2 -c "/tmp/d4-$name.rc" >"/tmp/d4-$name.log" 2>&1 &
  pid=$!
  sleep 3
  if kill -0 "$pid" 2>/dev/null; then echo "$name: ALIVE" >>"$OUT"; else echo "$name: DEAD $(tail -1 /tmp/d4-$name.log | cut -c1-90)" >>"$OUT"; fi
  kill "$pid" 2>/dev/null
  sleep 0.4
}

# 1) 위치만 top
run a_top 'panel_position = top center horizontal' 'panel_items = TC'
# 2) + 패널 옵션
run b_opt 'panel_position = top center horizontal' 'panel_items = TC' 'wm_menu = 0' 'panel_dock = 0' 'panel_layer = top' 'strut_policy = follow_size' 'panel_window_name = sangdan' 'panel_padding = 4 0 4'
# 3) + 타스크바 옵션
run c_task 'panel_position = top center horizontal' 'panel_items = TC' 'taskbar_mode = single_desktop' 'taskbar_padding = 6 3 6' 'taskbar_background_id = 0' 'taskbar_name = 0' 'task_icon = 1' 'task_text = 1' 'task_maximum_size = 190 26' 'task_padding = 5 2' 'task_font = Noto Sans CJK KR 9' 'task_font_color = #dfe2ea 100' 'task_active_font_color = #ffffff 100' 'task_background_id = 0' 'task_active_background_id = 0' 'task_icon_asb = 100 0 0'
# 4) + 런처 옵션
run d_launch 'panel_position = top center horizontal' 'panel_items = LTC' 'launcher_padding = 4 2 4' 'launcher_background_id = 0' 'launcher_icon_size = 20' 'launcher_icon_asb = 100 0 0' 'launcher_item_app = /root/.local/share/applications/desk-menu.desktop'
# 5) + execp 옵션 전부
run e_execp 'panel_position = top center horizontal' 'panel_items = TE' 'execp = new' 'execp_command = /root/desk-status.sh' 'execp_interval = 20' 'execp_has_icon = 0' 'execp_cache_icon = 0' 'execp_font = Noto Sans CJK KR 9' 'execp_font_color = #b9bfcc 100' 'execp_markup = 1' 'execp_background_id = 0' 'execp_centered = 0' 'execp_icon_w = 0'
# 6) + 시계 옵션
run f_clock 'panel_position = top center horizontal' 'panel_items = TC' 'time1_format = %H:%M' 'time1_font = Noto Sans CJK KR Bold 10' 'clock_font_color = #ffffff 100' 'clock_padding = 8 2 8' 'clock_background_id = 0'
# 7) + 배경 두 개
run g_bg 'panel_position = top center horizontal' 'panel_items = TC' 'panel_background_id = 0' 'background_color = #16171d 92' 'border_color = #ffffff 0' 'rounded = 0' 'border_width = 0' 'background_color = #ffffff 0'
# 8) 실제 파일 그대로
run h_real 'panel_position = top center horizontal' 'panel_items = TC'
cp /root/.config/tint2/toprc /tmp/d4-real.rc
tint2 -c /tmp/d4-real.rc >/tmp/d4-real.log 2>&1 &
pid=$!; sleep 3
if kill -0 "$pid" 2>/dev/null; then echo "real: ALIVE" >>"$OUT"; else echo "real: DEAD $(tail -1 /tmp/d4-real.log | cut -c1-90)" >>"$OUT"; fi
kill "$pid" 2>/dev/null
chmod 644 "$OUT"
