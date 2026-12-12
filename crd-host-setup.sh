#!/usr/bin/env bash
# Chrome Remote Desktop 호스트 설치 (헤드리스 Ubuntu/Debian VPS, root)
# 근거: Google 공식 문서 docs.cloud.google.com/architecture/chrome-desktop-remote-on-compute-engine
#       (Last reviewed 2025-05-12) 의 Linux(headless) 절차 그대로
# 대상: Altare 1호기(yjun-ubuntu-26) 같은 root·systemd·amd64 서버
# 실행: sudo bash crd-host-setup.sh
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "root로 실행하세요:  sudo bash $0"
  exit 1
fi

ARCH="$(uname -m)"
if [ "$ARCH" != "x86_64" ]; then
  echo "이 스크립트는 amd64(x86_64) 전용입니다. 현재 아키텍처: $ARCH"
  echo "Google은 chrome-remote-desktop 패키지를 amd64로만 배포합니다(ARM 서버 불가)."
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo "[1/5] 기본 패키지 + Xfce 데스크톱 설치 (수백 MB, 3~6분)"
apt-get update -y
apt-get install -y curl gpg xfce4 desktop-base dbus-x11 xscreensaver fonts-noto-cjk fonts-nanum

echo "[2/5] Google 저장소 등록"
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub \
  | gpg --dearmor -o /etc/apt/trusted.gpg.d/chrome-remote-desktop.gpg
echo "deb [arch=amd64] https://dl.google.com/linux/chrome-remote-desktop/deb stable main" \
  > /etc/apt/sources.list.d/chrome-remote-desktop.list
apt-get update -y

echo "[3/5] chrome-remote-desktop 설치"
apt-get install -y chrome-remote-desktop

echo "[4/5] 세션을 Xfce로 고정 (3D 가속 끔 — CRD는 3D 미지원)"
echo 'exec /etc/X11/Xsession /usr/bin/xfce4-session' > /etc/chrome-remote-desktop-session
chmod 644 /etc/chrome-remote-desktop-session

echo "[5/5] 화면에 붙은 디스플레이 매니저 끄기 (서버에는 모니터가 없음)"
for dm in lightdm gdm3 sddm; do
  systemctl disable --now "$dm" 2>/dev/null || true
done

echo
echo "설치 완료. 남은 한 단계는 승인 코드입니다:"
echo "  1) Mac의 Chrome에서 https://remotedesktop.google.com/headless 열기"
echo "  2) Begin → Authorize → 나오는 명령(DISPLAY= /opt/google/chrome-remote-desktop/start-host ...) 복사"
echo "  3) 이 서버 터미널에 그대로 붙여넣고, 물어보면 6자리 PIN 입력"
echo "     (장치 이름을 붙이려면 명령 끝에  --name=yjun-server  추가)"
echo "확인:  systemctl status chrome-remote-desktop --no-pager"
echo "접속:  아이폰 Safari → https://remotedesktop.google.com/access"
