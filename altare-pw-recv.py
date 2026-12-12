#!/usr/bin/env python3
"""일회용 수신기 — HTTPS(터널)로 받은 POST 본문을 파일에 저장하고 바로 종료한다.
비밀번호 자체는 이 스크립트를 지나 콘솔/로그에 남지 않는다.
사용: python3 altare-pw-recv.py <TOKEN> [저장경로] [포트]
"""
import http.server, os, pathlib, sys, threading

TOKEN = sys.argv[1]
DEST = sys.argv[2] if len(sys.argv) > 2 else "/root/.vnc/pwplain"
PORT = int(sys.argv[3]) if len(sys.argv) > 3 else 6080


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        if self.headers.get("X-Token") != TOKEN:
            self.send_response(403)
            self.end_headers()
            return
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n)
        p = pathlib.Path(DEST)
        p.parent.mkdir(parents=True, exist_ok=True)
        fd = os.open(DEST, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        os.write(fd, body)
        os.close(fd)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"stored\n")
        threading.Thread(target=self.server.shutdown, daemon=True).start()

    def log_message(self, *a):
        pass


class Server(http.server.HTTPServer):
    allow_reuse_address = True


if __name__ == "__main__":
    Server(("127.0.0.1", PORT), Handler).serve_forever()
