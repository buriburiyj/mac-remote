#!/usr/bin/env bash
# Altare 샌드박스(컨테이너, systemd 없음)에 XFCE + Xvfb + x11vnc + noVNC 설치
# 서비스 등록 없이 스크립트로 띄우는 방식(컨테이너는 systemd가 없음)
set -uo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "=== [1] 패키지 설치"
apt-get update -qq
apt-get install -y --no-install-recommends \
  xvfb x11vnc dbus-x11 x11-utils x11-xserver-utils xdotool \
  xfce4 xfce4-terminal xfce4-panel xfwm4 thunar \
  fonts-noto-cjk fonts-nanum \
  novnc websockify 2>&1 | tail -6

echo "=== [2] 설치 결과"
for p in xvfb x11vnc novnc websockify xfce4 xfce4-terminal; do
  dpkg -l "$p" 2>/dev/null | awk -v p="$p" '$1=="ii"{print p, $3}'
done
ls /usr/share/novnc/vnc.html 2>&1

echo "=== [3] 디스크"
df -h / | tail -1

echo "=== DONE altare-desktop-setup"
