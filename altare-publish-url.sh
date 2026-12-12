#!/usr/bin/env bash
# 현재 터널 주소를 '자동 갱신 릴레이'(ntfy.sh 공개 토픽)에 올린다.
#  · 서버에는 어떤 토큰·비밀번호도 두지 않는다(공개 채널에 주소만 게시).
#  · VNC 비밀번호가 적용된 상태에서만 게시한다.
TOPIC="yjun-desk-7f3a91c4d2b85e60"          # mac-remote 페이지가 읽는 토픽
URL=$(cat /root/desk-url.txt 2>/dev/null | tr -d '[:space:]')

[ -s /root/.vnc/passwd ] || { echo "publish: skip (no vnc password)"; exit 0; }
case "$URL" in
  https://*.trycloudflare.com) ;;
  *) echo "publish: skip (bad url: ${URL:-empty})"; exit 0 ;;
esac

curl -fsS -m 20 -H "Title: Altare 데스크톱 주소" -H "Tags: desktop_computer" \
     -H "Cache: yes" -d "$URL" "https://ntfy.sh/$TOPIC" >/dev/null \
  && echo "publish: ok $URL" || echo "publish: failed"
