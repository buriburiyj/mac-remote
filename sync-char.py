#!/usr/bin/env python3
"""chat.html의 최신 캐릭터 렌더링 코드(SHAPES/MATS/CHO/EYE/charSVG)를 다른 페이지에 그대로 복사한다."""
import re, sys, pathlib

root = pathlib.Path(__file__).resolve().parent
src = (root / 'chat.html').read_text(encoding='utf-8')

START = '// 모양 14개'
END_MARK = "'</g></svg>';\n}"

def region(text):
    i = text.index(START)
    j = text.index(END_MARK, i) + len(END_MARK)
    return i, j

# 1) A: 모양14개 ~ const CHO 배열 끝
i0, _ = region(src)
cho = src.index('const CHO = [', i0)
cho_end = src.index('\n', cho) + 1
A = src[i0:cho_end]

# 2) B: function rgb( ~ charSVG 끝
rgb = src.index('function rgb(h){', cho_end)
_, j_end = region(src)
B = src[rgb:j_end]

BLOCK = A + '\n' + B

for name in ('mac.html', 'me.html', 'explore.html'):
    p = root / name
    t = p.read_text(encoding='utf-8')
    s, e = region(t)
    t2 = t[:s] + BLOCK + t[e:]
    p.write_text(t2, encoding='utf-8')
    print(name, 'updated', len(t), '->', len(t2))
