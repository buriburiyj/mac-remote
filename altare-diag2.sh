#!/usr/bin/env bash
# tint2가 왜 바로 죽는지 확인 — 여러 설정으로 4초씩 띄워 보고 결과를 공개 읽기용 파일에 남긴다.
export DISPLAY=:1
OUT=/usr/share/novnc/diag2.txt
: > "$OUT"

echo "== env $(date '+%F %T')" >>"$OUT"

test_cfg () {
  name=$1; cfg=$2
  pkill -f "tint2 -c $cfg" 2>/dev/null
  sleep 0.5
  tint2 -c "$cfg" >/tmp/t2-$name.log 2>&1 &
  pid=$!
  sleep 4
  if kill -0 "$pid" 2>/dev/null; then echo "$name: ALIVE (pid $pid)" >>"$OUT"; else echo "$name: DEAD" >>"$OUT"; fi
  sed "s/^/   $name| /" /tmp/t2-$name.log | tail -4 >>"$OUT"
  kill "$pid" 2>/dev/null
  sleep 0.5
}

echo -e 'panel_monitor = all\npanel_position = bottom center horizontal\npanel_size = 100% 30\n' >/tmp/min.rc
test_cfg min  /tmp/min.rc
test_cfg dock /root/.config/tint2/dockrc
test_cfg top  /root/.config/tint2/toprc

echo "== version $(tint2 -v 2>&1 | head -1)" >>"$OUT"
chmod 644 "$OUT"
