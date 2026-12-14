#!/usr/bin/env python3
"""배포된 GitHub Pages 페이지를 375px로 열어 작업 카드·최신 캐릭터를 캡처한다(Worker 응답은 모의)."""
import json, re, pathlib
from playwright.sync_api import sync_playwright

BASE = 'https://buriburiyj.github.io/mac-remote/'
OUT = pathlib.Path('/workspace/downloads')

def route_handler(route, request):
    url = request.url
    path = re.sub(r'^https://core-chat\.buriburiyejun\.workers\.dev', '', url)
    cors = {'access-control-allow-origin': '*', 'access-control-allow-headers': 'authorization,content-type'}
    if request.method == 'OPTIONS':
        return route.fulfill(status=204, headers=cors, body='')
    def send(obj, status=200):
        route.fulfill(status=status, headers=dict(cors, **{'content-type': 'application/json'}), body=json.dumps(obj, ensure_ascii=False))
    if path.startswith('/mac/command'):
        return send({'ok': True, 'posted': '깨워'})
    if path.startswith('/mac'):
        return send({'state': '대기 중', 'awake': False, 'last_check': '2026-12-14 21:31 (한국시간)',
                     'battery': {'percent': 74, 'charging': True}, 'remaining_minutes': 112,
                     'evidence': 'pmset -g log', 'recent': [{'time': '21:24', 'text': '다운로드 폴더 정리 완료'}]})
    if path.startswith('/task/answer') or path.startswith('/task/stop'):
        return send({'ok': True})
    if path.startswith('/task') and request.method == 'POST':
        return send({'ok': True, 'id': 'k3n8d1', 'text': '맥 다운로드 폴더 정리해 줘', 'mac_state': '대기 중', 'woke': True})
    if path.startswith('/task'):
        prog = {'state': '승인 대기', 'step': 3,
                'steps': ['다운로드 폴더 목록을 읽었어요', '종류별 폴더를 만들었어요', '옛 설치 파일을 지우려 해요'],
                'updated': '2026-12-14 21:32:41'}
        return send({'ok': True, 'id': 'k3n8d1',
                     'progress': {'body': '[진행] k3n8d1 ' + json.dumps(prog, ensure_ascii=False), 'at': '2026-12-14T21:32:41+09:00'},
                     'approval': {'body': '[승인요청] k3n8d1 옛 설치 파일 3개를 지워도 될까요? (Downloads/setup_old.dmg 외 2개)', 'at': '2026-12-14T21:32:44+09:00'},
                     'waiting_approval': True})
    if path.startswith('/chat'):
        return send({'reply': '맥한테 넘길게!', 'model': 'groq/gpt-oss-120b'})
    return send([])

with sync_playwright() as p:
    b = p.chromium.launch()
    ctx = b.new_context(viewport={'width': 375, 'height': 812}, device_scale_factor=2,
                        locale='ko-KR', timezone_id='Asia/Seoul')
    ctx.route('https://core-chat.buriburiyejun.workers.dev/**', route_handler)
    ctx.add_init_script("localStorage.setItem('core.cfg', JSON.stringify({name:'코어',color:'#FF8A1F',pw:'live-check',convs:[],conv:'c1',shape:null,mat:0}))")
    errs = []
    pg = ctx.new_page(); pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(BASE + 'chat.html', wait_until='networkidle')
    pg.wait_for_timeout(1000)
    pg.fill('#in', '맥 다운로드 폴더 정리해 줘')
    pg.locator('#send').dispatch_event('click')
    pg.wait_for_selector('.task', timeout=10000)
    pg.wait_for_timeout(2000)
    pg.mouse.click(180, 300)  # 포커스 풀어 하단 탭까지 보이게
    pg.wait_for_timeout(400)
    txt = pg.locator('.task').first.inner_text()
    print('--- live chat card ---\n' + txt)
    pg.screenshot(path=str(OUT / 'mac-remote-task-card-final.png'))

    pg2 = ctx.new_page(); pg2.on('pageerror', lambda e: errs.append(str(e)))
    pg2.goto(BASE + 'mac.html', wait_until='networkidle')
    pg2.wait_for_timeout(2000)
    pg2.screenshot(path=str(OUT / 'mac-page-synced-final.png'))

    pg3 = ctx.new_page(); pg3.on('pageerror', lambda e: errs.append(str(e)))
    pg3.goto(BASE + 'explore.html', wait_until='networkidle')
    pg3.wait_for_timeout(1500)
    pg3.screenshot(path=str(OUT / 'explore-page-synced-final.png'))

    pg4 = ctx.new_page(); pg4.on('pageerror', lambda e: errs.append(str(e)))
    pg4.goto(BASE + 'me.html', wait_until='networkidle')
    pg4.wait_for_timeout(1500)
    pg4.screenshot(path=str(OUT / 'me-page-synced-final.png'))
    print('errors:', errs if errs else 'none')
    b.close()
