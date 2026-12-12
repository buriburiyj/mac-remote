#!/usr/bin/env bash
# Altare 샌드박스(컨테이너, systemd 없음)에서 Chrome Remote Desktop 호스트가
# 실제로 뜰 수 있는지 확인하는 진단 스크립트. 설치만 하고 등록(승인 코드)은 하지 않는다.
set -uo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "=== [0] 환경"
uname -m; id; ps -p 1 -o comm=

echo "=== [1] 패키지"
apt-get update -qq || exit 1
apt-get install -y -qq curl gpg ca-certificates 2>&1 | tail -3

echo "=== [2] Google 저장소"
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub \
  | gpg --dearmor -o /etc/apt/trusted.gpg.d/chrome-remote-desktop.gpg || exit 1
echo 'deb [arch=amd64] https://dl.google.com/linux/chrome-remote-desktop/deb stable main' \
  > /etc/apt/sources.list.d/chrome-remote-desktop.list
apt-get update -qq || exit 1

echo "=== [3] chrome-remote-desktop 설치"
apt-get install -y -qq chrome-remote-desktop 2>&1 | tail -5
dpkg -l chrome-remote-desktop 2>/dev/null | tail -1

echo "=== [4] 호스트 스크립트의 systemd 의존"
ls -l /opt/google/chrome-remote-desktop/ 2>&1 | head -10
grep -n -m 15 -E "systemctl|systemd-run|systemd" /opt/google/chrome-remote-desktop/chrome-remote-desktop 2>&1 | head -15

echo "=== [5] start-host 실행 파일"
/opt/google/chrome-remote-desktop/start-host --help 2>&1 | head -25

echo "=== [6] python 모듈 의존"
head -3 /opt/google/chrome-remote-desktop/chrome-remote-desktop 2>&1
python3 --version 2>&1

echo "=== [7] unit 파일"
ls /lib/systemd/system/ 2>/dev/null | grep -i chrome

echo "=== DONE crd-probe"
