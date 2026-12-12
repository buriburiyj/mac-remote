#!/usr/bin/env bash
# Altare 샌드박스 진입점 — 데스크톱(v5)과 cloudflared 터널을 보장하고
# 현재 공개 주소를 /root/desk-url.txt 에 적은 뒤, 자동 갱신용 릴레이에 올린다.
# 스케줄(15분 주기)에서 반복 호출해도 안전하다.
LOGD=/root/desk-logs
mkdir -p "$LOGD"
BASE=https://raw.githubusercontent.com/buriburiyj/mac-remote/crd-host

V=$(date +%s)   # GitHub raw 캐시(약 5분) 회피
curl -fsSL "$BASE/altare-desk-run7.sh?v=$V"    -o /root/desk-run7.sh    || exit 1
curl -fsSL "$BASE/altare-desk-tunnel.sh?v=$V"  -o /root/desk-tunnel.sh  || exit 1
curl -fsSL "$BASE/altare-publish-url.sh?v=$V"  -o /root/desk-publish.sh || exit 1

bash /root/desk-run7.sh   >>"$LOGD/boot.log" 2>&1
bash /root/desk-tunnel.sh >>"$LOGD/boot.log" 2>&1

URL=$(grep -o "https://[a-z0-9-]*\.trycloudflare\.com" "$LOGD/cloudflared.log" 2>/dev/null | tail -1)
echo "${URL}" > /root/desk-url.txt
bash /root/desk-publish.sh >>"$LOGD/boot.log" 2>&1
echo "$(date '+%F %T') boot: ${URL:-no-url}" >>"$LOGD/boot.log"
