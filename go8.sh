#!/usr/bin/env bash
# Altare 데스크톱 다시 켜기 — 항상 최신 부트 스크립트를 받아 실행한다(이 파일은 바뀌지 않음)
B=https://raw.githubusercontent.com/buriburiyj/mac-remote/crd-host
curl -fsSL "$B/altare-boot.sh?v=$(date +%s)" -o /root/desk-boot.sh || exit 1
chmod +x /root/desk-boot.sh
bash /root/desk-boot.sh
