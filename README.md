# mac-remote

**맥에서 일하는 AI 비서 '코어'를 폰에서 여는 웹 화면 (PWA)** — [buriburiyj.github.io/mac-remote](https://buriburiyj.github.io/mac-remote/)

홈 화면에 추가하면 앱처럼 열리는 정적 웹앱입니다. 서버 없이 GitHub API(이슈 댓글)를 큐로 삼아 맥에게 명령을 보내고, 맥 상태·기억·자주 시키는 일을 화면별로 보여 줍니다.

## 화면

| 페이지 | 하는 일 |
| --- | --- |
| `index.html` | 맥 리모컨 — 상태 확인, 깨우기·재우기, 시간 연장·단축, 원격 화면 바로가기 |
| `chat.html` | 코어와 대화 |
| `mac.html` | 맥 상태, 자동 개발, 맥 다루기 |
| `me.html` | 모습 꾸미기, 오늘 쓴 만큼, 설정, 기억 목록 |
| `explore.html` | 이렇게 시켜 보세요 (추천 작업) |

## 구성

```
mac-remote/
├── index.html · chat.html · mac.html · me.html · explore.html
├── manifest.json · sw.js      # PWA 매니페스트·서비스 워커
├── icon-180/192/512.png
├── capture-final.py           # 화면 캡처 도우미
├── sync-char.py               # 캐릭터 동기화
├── test-task-card.py          # 작업 카드 테스트
└── .github/
    ├── ISSUE_TEMPLATE/task.yml
    ├── scripts/capture_pages.py
    └── workflows/             # add-task, main-check, pr-check, morning-report
```

## 사용

1. iOS Safari에서 `/mac-remote/chat.html`을 열고 **홈 화면에 추가**합니다.
2. 각 화면의 설정 칸에 저장소·이슈 번호·토큰을 한 번 저장하면, 이후 15초마다 상태를 새로 읽습니다.

## 자동화

- `add-task.yml` — 이슈가 열리면 작업 목록 카드로 정리
- `main-check.yml` / `pr-check.yml` — 푸시·PR 점검
- `morning-report.yml` — 매일 07:30(KST) 아침 보고

워크플로는 최소 권한(`contents: read` 등)으로 동작합니다.
