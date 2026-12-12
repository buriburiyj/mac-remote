#!/usr/bin/env bash
# Altare 샌드박스 부팅/스케줄 진입점 — 데스크톱(XFCE+noVNC)과 cloudflared 터널을 보장하고
# 현재 공개 주소를 /root/desk-url.txt 에 적는다.
LOGD=/root/desk-logs
mkdir -p "$LOGD"
BASE=https://raw.githubusercontent.com/buriburiyj/mac-remote/crd-host

[ -s /root/desk-run.sh ] || curl -fsSL "$BASE/altare-desk-run.sh" -o /root/desk-run.sh
[ -s /root/desk-tunnel.sh ] || curl -fsSL "$BASE/altare-desk-tunnel.sh" -o /root/desk-tunnel.sh

bash /root/desk-run.sh >>"$LOGD/boot.log" 2>&1
bash /root/desk-tunnel.sh >>"$LOGD/boot.log" 2>&1

URL=$(grep -o "https://[a-z0-9-]*\.trycloudflare\.com" "$LOGD/cloudflared.log" 2>/dev/null | tail -1)
echo "$URL" > /root/desk-url.txt
echo "$(date '+%F %T') boot: ${URL:-no-url}" >>"$LOGD/boot.log"
