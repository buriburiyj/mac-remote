#!/usr/bin/env python3
"""chat.html 작업 카드 로컬 검증: 정적 서버 + Worker 응답 모의(Playwright route)."""
import json, re, threading, http.server, socketserver, functools, time, sys, pathlib
from playwright.sync_api import sync_playwright

ROOT = '/workspace/mac-remote'
PORT = 8795
LOG = []          # mock이 받은 요청 기록
MODE = {'task': 'running'}   # running | approval | done

def handle_route(route, request):
    url = request.url
    path = re.sub(r'^https://core-chat\.buriburiyejun\.workers\.dev', '', url)
    cors = {
        'access-control-allow-origin': '*',
        'access-control-allow-headers': 'authorization,content-type',
        'access-control-allow-methods': 'GET,POST,OPTIONS',
    }
    if request.method == 'OPTIONS':
        return route.fulfill(status=204, headers=cors, body='')
    body = None
    if request.method == 'POST':
        try: body = request.post_data_json
        except Exception: body = request.post_data
    LOG.append((request.method, path, body))
    def send(obj, status=200):
        route.fulfill(status=status, headers=dict(cors, **{'content-type': 'application/json'}),
                      body=json.dumps(obj, ensure_ascii=False))

    if path.startswith('/mac/command'):
        return send({'ok': True, 'posted': '깨워'})
    if path.startswith('/mac'):
        return send({'state': '대기 중', 'awake': False, 'last_check': '2026-12-14 21:10 (한국시간)',
                     'battery': {'percent': 74, 'charging': True}, 'remaining_minutes': 120})
    if path.startswith('/task/answer'):
        return send({'ok': True, 'id': (body or {}).get('id'), 'answer': (body or {}).get('answer')})
    if path.startswith('/task/stop'):
        return send({'ok': True, 'id': (body or {}).get('id')})
    if path.startswith('/task') and request.method == 'POST':
        return send({'ok': True, 'id': 'k3n8d1', 'issue': 1, 'text': (body or {}).get('text'),
                     'mac_state': '대기 중', 'woke': True})
    if path.startswith('/task'):
        tid = 'k3n8d1'
        if MODE['task'] == 'running':
            prog = {'state': '실행 중', 'step': 2, 'steps': ['다운로드 폴더 목록을 읽었어요', '종류별 폴더를 만들었어요'],
                    'started': '2026-12-14 21:12:08', 'updated': '2026-12-14 21:12:31'}
            return send({'ok': True, 'id': tid, 'progress': {'body': '[진행] %s %s' % (tid, json.dumps(prog, ensure_ascii=False)), 'at': '2026-12-14T21:12:31+09:00'},
                         'approval': None, 'waiting_approval': False})
        if MODE['task'] == 'approval':
            prog = {'state': '승인 대기', 'step': 3, 'steps': ['다운로드 폴더 목록을 읽었어요', '종류별 폴더를 만들었어요', '옛 설치 파일을 지우려 해요'],
                    'updated': '2026-12-14 21:12:50'}
            return send({'ok': True, 'id': tid,
                         'progress': {'body': '[진행] %s %s' % (tid, json.dumps(prog, ensure_ascii=False)), 'at': '2026-12-14T21:12:50+09:00'},
                         'approval': {'body': '[승인요청] %s 옛 설치 파일 3개를 지워도 될까요? (Downloads/setup_old.dmg 외 2개)' % tid, 'at': '2026-12-14T21:12:52+09:00'},
                         'waiting_approval': True})
        prog = {'state': '완료', 'step': 4, 'steps': ['다운로드 폴더 목록을 읽었어요', '종류별 폴더를 만들었어요', '옛 설치 파일을 지웠어요', '결과를 정리했어요'],
                'result': '다운로드 폴더를 정리했어요.\n· 설치 파일 3개 → apps/\n· 사진 12개 → photos/\n남은 공간: 18.4GB'}
        return send({'ok': True, 'id': tid, 'progress': {'body': '[진행] %s %s' % (tid, json.dumps(prog, ensure_ascii=False)), 'at': '2026-12-14T21:13:20+09:00'},
                     'approval': None, 'waiting_approval': False})
    if path.startswith('/chat'):
        return send({'reply': '안녕! 오늘 뭐 도와줄까?', 'model': 'groq/gpt-oss-120b'})
    if path.startswith('/history'):
        return send([])
    return send({'error': 'not found'}, 404)


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass

def serve():
    handler = functools.partial(Quiet, directory=ROOT)
    httpd = socketserver.ThreadingTCPServer(('127.0.0.1', PORT), handler)
    httpd.daemon_threads = True
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    return httpd

def main():
    httpd = serve()
    out = pathlib.Path('/workspace/downloads')
    out.mkdir(exist_ok=True)
    fails = []
    with sync_playwright() as p:
        b = p.chromium.launch()
        ctx = b.new_context(viewport={'width': 375, 'height': 812}, device_scale_factor=2,
                            locale='ko-KR', timezone_id='Asia/Seoul')
        ctx.route('https://core-chat.buriburiyejun.workers.dev/**', handle_route)
        ctx.add_init_script("localStorage.setItem('core.cfg', JSON.stringify({name:'코어',color:'#FF8A1F',pw:'mock-pw',convs:[],conv:'c1',shape:null,mat:0}))")
        page = ctx.new_page()
        errors = []
        page.on('pageerror', lambda e: errors.append(str(e)))
        page.goto('http://127.0.0.1:%d/chat.html' % PORT)
        page.wait_for_timeout(1200)

        # 1) 맥 작업 의도 → /task 로 넘어가고 카드 생성
        def send_msg(pg, text):
            pg.fill('#in', text)
            pg.locator('#send').dispatch_event('click')

        send_msg(page, '맥 다운로드 폴더 정리해 줘')
        page.wait_for_selector('.task', timeout=8000)
        page.wait_for_timeout(1800)   # 첫 폴링
        card = page.locator('.task').first
        txt = card.inner_text()
        print('--- card (running) ---\n' + txt)
        for need in ['다운로드 폴더 정리해 줘', '그동안 다른 얘기 하셔도 돼요', '■ 정지']:
            if need not in txt: fails.append('카드에 빠짐: ' + need)
        got = [x for x in LOG if x[1].startswith('/task') ]
        print('mock requests:', [(m, p_) for m, p_, _ in LOG])
        if not any(p_ == '/mac/command' for _, p_, _ in LOG): fails.append('/mac/command 깨우기 호출 없음')
        if not any(body and body.get('text') == '맥 다운로드 폴더 정리해 줘' for m, p_, body in LOG if p_ == '/task'):
            fails.append('/task 본문 text 불일치')
        # 깨우는 중 표기
        page.evaluate("TASKS[0].state='깨우는 중'; drawTask(TASKS[0])")
        wake_txt = page.locator('.task').first.inner_text()
        print('--- wake state ---\n' + wake_txt.split('\n')[1])
        if '맥 깨우는 중..(최대 10분)' not in wake_txt: fails.append('깨우는 중 문구 없음')
        page.screenshot(path=str(out / 'mac-remote-task-card-wake.png'))
        page.evaluate("TASKS[0].state='실행 중'; drawTask(TASKS[0])")
        page.screenshot(path=str(out / 'mac-remote-task-card-running.png'))

        # 2) 승인요청 → 허락/거절 버튼
        MODE['task'] = 'approval'
        print('waiting for 15s poll...')
        page.wait_for_timeout(16000)
        card = page.locator('.task').first
        txt = card.inner_text()
        print('--- card (approval) ---\n' + txt)
        if '허락' not in txt or '거절' not in txt: fails.append('승인 버튼 없음')
        if '지워도 될까요' not in txt: fails.append('승인 질문 없음')
        if 'k3n8d1 옛' in txt: fails.append('승인 질문에 작업 id가 남음')
        page.screenshot(path=str(out / 'mac-remote-task-card-approval.png'))
        page.locator('.task .ans .yes').first.click()
        page.wait_for_timeout(800)
        ans = [b_ for m, p_, b_ in LOG if p_ == '/task/answer']
        print('answer posts:', ans)
        if not ans or ans[0].get('answer') != '허락' or ans[0].get('id') != 'k3n8d1': fails.append('/task/answer 본문 불일치')

        # 3) 완료 → 결과 표시 + 폴링 종료
        MODE['task'] = 'done'
        page.wait_for_timeout(16000)
        txt = page.locator('.task').first.inner_text()
        print('--- card (done) ---\n' + txt)
        if '완료' not in txt or '18.4GB' not in txt: fails.append('완료/결과 표시 안 됨')
        n_before = len([1 for m, p_, _ in LOG if p_.startswith('/task?') and m == 'GET'])
        page.wait_for_timeout(16000)
        n_after = len([1 for m, p_, _ in LOG if p_.startswith('/task?') and m == 'GET'])
        print('GET /task polls before/after:', n_before, n_after)
        if n_after != n_before: fails.append('완료 뒤에도 폴링 계속됨')
        page.screenshot(path=str(out / 'mac-remote-task-card-done.png'))

        # 4) 정지 버튼
        MODE['task'] = 'running'
        send_msg(page, '맥에서 1GB 넘는 큰 파일 찾아줘')
        page.wait_for_timeout(1500)
        cards = page.locator('.task')
        print('task cards:', cards.count())
        cards.last.locator('.stop').click()
        page.wait_for_timeout(1000)
        stops = [b_ for m, p_, b_ in LOG if p_ == '/task/stop']
        print('stop posts:', stops)
        if not stops or stops[0].get('id') != 'k3n8d1': fails.append('/task/stop 본문 불일치')

        # 5) 일반 대화는 /chat
        n_chat = len([1 for m, p_, _ in LOG if p_ == '/chat'])
        send_msg(page, '안녕')
        page.wait_for_timeout(1200)
        n_chat2 = len([1 for m, p_, _ in LOG if p_ == '/chat'])
        if n_chat2 != n_chat + 1: fails.append('일반 대화가 /chat 로 안 감')
        if '오늘 뭐 도와줄까' not in page.locator('#list').inner_text(): fails.append('/chat 답이 화면에 없음')

        # 6) ?ask= 자동 실행
        page2 = ctx.new_page()
        page2.on('pageerror', lambda e: errors.append(str(e)))
        page2.goto('http://127.0.0.1:%d/chat.html?ask=%s' % (PORT, '맥 저장 공간 얼마나 남았어?' ))
        page2.wait_for_timeout(2500)
        print('--- ask page ---\n' + page2.locator('#list').inner_text()[:300])
        if not any(body and body.get('text') == '맥 저장 공간 얼마나 남았어?' for m, p_, body in LOG if p_ == '/task'):
            fails.append('?ask= 요청이 /task 로 안 감')
        page2.screenshot(path=str(out / 'mac-remote-task-ask.png'))

        # 7) 캐릭터 렌더링 (상단 아바타)
        av = page.locator('#avatar')
        page.screenshot(path=str(out / 'mac-remote-chat-avatar.png'), clip=av.bounding_box())
        if errors: fails.append('페이지 오류: ' + ' | '.join(errors[:3]))
        b.close()
    httpd.shutdown()
    print('\n=== RESULT ===')
    print('FAILS:', fails if fails else 'none')

if __name__ == '__main__':
    main()
