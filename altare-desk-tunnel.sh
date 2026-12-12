#!/usr/bin/env bash
# noVNC(127.0.0.1:6080)를 Cloudflare 무료 quick tunnel로 HTTPS 공개한다.
# 계정·카드 불필요. 매번 새 주소(https://<무작위>.trycloudflare.com)가 발급된다.
LOGD=/root/desk-logs
mkdir -p "$LOGD"
CF=/root/cloudflared

if [ ! -x "$CF" ]; then
  echo "cloudflared 내려받는 중..."
  curl -fsSL -o "$CF" https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 || exit 1
  chmod +x "$CF"
fi

if pgrep -f "cloudflared tunnel" >/dev/null; then
  echo "이미 실행 중"
else
  nohup "$CF" tunnel --no-autoupdate --protocol http2 --url http://127.0.0.1:6080 >>"$LOGD/cloudflared.log" 2>&1 &
fi

for i in $(seq 1 20); do
  URL=$(grep -o "https://[a-z0-9-]*\.trycloudflare\.com" "$LOGD/cloudflared.log" 2>/dev/null | head -1)
  [ -n "$URL" ] && break
  sleep 2
done

echo "PUBLIC_URL=${URL:-none}"
