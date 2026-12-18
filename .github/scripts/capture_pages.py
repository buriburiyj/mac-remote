import functools
import http.server
import json
import pathlib
import re
import sys
import threading

from playwright.sync_api import sync_playwright

root = pathlib.Path(sys.argv[1]).resolve()
out = pathlib.Path(sys.argv[2]).resolve()
out.mkdir(parents=True, exist_ok=True)

PAGES = ["chat.html", "mac.html", "me.html", "explore.html"]
WORKER = "https://core-chat.buriburiyejun.workers.dev"
CORS = {
    "access-control-allow-origin": "*",
    "access-control-allow-headers": "authorization,content-type",
    "access-control-allow-methods": "GET, POST, DELETE, OPTIONS",
}


def mock_route(route, request):
    # Worker 응답은 모의 (비밀값 없이 화면만 그리게). 실제 요청은 보내지 않는다.
    if request.method == "OPTIONS":
        return route.fulfill(status=204, headers=CORS, body="")

    def send(obj, status=200):
        return route.fulfill(
            status=status,
            headers=dict(CORS, **{"content-type": "application/json; charset=utf-8"}),
            body=json.dumps(obj, ensure_ascii=False),
        )

    path = re.sub(r"^" + re.escape(WORKER), "", request.url)
    if path.startswith("/push/vapid-public-key"):
        return send({"ok": True, "publicKey": "BMLEgrveo2ZdimskSlD6ze8ly0kY2g-cKXKua-Baosm2nqNLkGvGS6zDzxhSi8Xvz6AqDXvU_ny5JzD3K_ypLA4"})
    if path.startswith("/mac"):
        return send({"state": "대기 중", "awake": False})
    if path.startswith("/history"):
        return send([])
    if path.startswith("/task"):
        return send({"ok": True})
    return send({})


class Handler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True


srv = Server(("127.0.0.1", 0), functools.partial(Handler, directory=str(root)))
port = srv.server_address[1]
threading.Thread(target=srv.serve_forever, daemon=True).start()

report = {"pages": {}, "errors": []}
with sync_playwright() as p:
    browser = p.chromium.launch()
    for name in PAGES:
        ctx = browser.new_context(
            viewport={"width": 375, "height": 812},
            device_scale_factor=2,
            locale="ko-KR",
            timezone_id="Asia/Seoul",
        )
        ctx.route(WORKER + "/**", mock_route)
        page = ctx.new_page()
        errs = []
        page.on("pageerror", lambda e, errs=errs: errs.append("pageerror: " + str(e)))
        page.on(
            "console",
            lambda m, errs=errs: errs.append("console.error: " + m.text) if m.type == "error" else None,
        )
        try:
            page.goto(f"http://127.0.0.1:{port}/{name}", wait_until="load", timeout=30000)
            page.wait_for_timeout(1500)
            page.screenshot(path=str(out / (pathlib.Path(name).stem + ".png")))
        except Exception as e:  # 타임아웃·페이지 없음도 실패로
            errs.append("open failed: " + str(e).splitlines()[0][:300])
            try:
                page.screenshot(path=str(out / (pathlib.Path(name).stem + ".png")))
            except Exception:
                pass
        ctx.close()
        report["pages"][name] = {"errors": errs}
        report["errors"].extend({"page": name, "error": e} for e in errs)
        print(f"[{name}] errors={len(errs)}")
        for e in errs:
            print("   ", e[:500])
    browser.close()
srv.shutdown()

(out / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
sys.exit(1 if report["errors"] else 0)
