#!/usr/bin/env bash
# Altare 데스크톱을 최신 스크립트로 다시 켜는 짧은 실행기 (콘솔에 긴 명령을 치지 않기 위한 것)
B=https://raw.githubusercontent.com/buriburiyj/mac-remote/crd-host
V=$(date +%s)
mkdir -p /root/desk-logs
curl -fsSL "$B/altare-desk-run6.sh?v=$V" -o /root/desk-run6.sh || { echo "run6 fetch fail" >/root/desk-logs/boot.out; exit 1; }
curl -fsSL "$B/altare-boot.sh?v=$V"     -o /root/desk-boot.sh   || { echo "boot fetch fail" >/root/desk-logs/boot.out; exit 1; }
chmod +x /root/desk-run6.sh /root/desk-boot.sh
bash /root/desk-boot.sh >/root/desk-logs/boot.out 2>&1
echo "=== done $(date '+%T')" >>/root/desk-logs/boot.out
