#!/usr/bin/env python3
"""50-URL A/B measurement, firecrawl-local 0.1.1 vs fastcrw 0.55.0 (2026-12-17).

Usage:
  LOCAL_URL=http://127.0.0.1:3002/v2/scrape LOCAL_TOKEN=... \
  FAST_URL=http://127.0.0.1:3000/v2/scrape python3 measure.py

Input: urls.txt, one URL per line (the published 50-URL corpus).
Output: responses_local.json, responses_fast.json, summary.json.
Each backend gets one pass over urls.txt, markdown format only, 3 workers,
request timeout 30000 ms, client timeout 90 s. Both passes run one after the other.
"""
import json, os, re, statistics, time, urllib.error, urllib.request, collections
from concurrent.futures import ThreadPoolExecutor

URLS = [u.strip() for u in open('urls.txt') if u.strip()]
LOCAL = (os.environ.get('LOCAL_URL', 'http://127.0.0.1:3002/v2/scrape'),
         {'Authorization': 'Bearer ' + os.environ.get('LOCAL_TOKEN', '')})
FAST = (os.environ.get('FAST_URL', 'http://127.0.0.1:3000/v2/scrape'), {})


def post(backend, url, timeout=90):
    endpoint, headers = backend
    body = json.dumps({'url': url, 'formats': ['markdown'], 'timeout': 30000}).encode()
    req = urllib.request.Request(endpoint, data=body, method='POST')
    req.add_header('content-type', 'application/json')
    for k, v in headers.items():
        req.add_header(k, v)
    t0 = time.monotonic()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
            code = r.status
    except urllib.error.HTTPError as e:
        raw = e.read()
        code = e.code
    except Exception as e:
        return {'ok': False, 'error': type(e).__name__ + ': ' + str(e),
                'latency_ms': int((time.monotonic() - t0) * 1000)}
    lat = int((time.monotonic() - t0) * 1000)
    try:
        j = json.loads(raw)
    except Exception:
        return {'ok': False, 'error': 'bad json', 'status': code, 'latency_ms': lat}
    md = ''
    if isinstance(j.get('data'), dict):
        md = j['data'].get('markdown') or ''
    ok = bool(j.get('success')) and code == 200 and len(md.strip()) > 0
    return {
        'ok': ok, 'status': code, 'latency_ms': lat, 'markdown': md,
        'warning': j['data'].get('warning') if isinstance(j.get('data'), dict) else None,
        'meta': {k: v for k, v in j['data'].items() if k != 'markdown'} if isinstance(j.get('data'), dict) else None,
        'response_success': j.get('success'),
    }


def run(backend, name):
    out = [None] * len(URLS)

    def one(i):
        out[i] = post(backend, URLS[i])

    with ThreadPoolExecutor(max_workers=3) as ex:
        list(ex.map(one, range(len(URLS))))
    with open(f'responses_{name}.json', 'w') as f:
        json.dump(out, f)
    return out


def boiler_metrics(md):
    lines = [l.strip() for l in md.splitlines() if l.strip()]
    n = len(lines) or 1
    norm = [re.sub(r'\s+', ' ', l) for l in lines]
    counts = collections.Counter(norm)
    # boilerplate line: link-only / image-only, or repeated elsewhere in the same document
    boiler = 0
    for l, key in zip(lines, norm):
        rest = re.sub(r'!\[[^\]]*\]\([^)]*\)', '', l)
        rest = re.sub(r'\[[^\]]*\]\([^)]*\)', '', rest)
        rest = re.sub(r'<[^>]+>', '', rest).strip(' -*#>|')
        if len(rest) == 0 or counts[key] >= 2:
            boiler += 1
    return {'lines': len(lines), 'chars': len(md),
            'boilerplate_pct': 100.0 * boiler / n,
            'words': set(re.findall(r'[a-z0-9]+', md.lower()))}


def summarize(name, out):
    ok = [r for r in out if r and r.get('ok')]
    print(name, 'success', len(ok), '/', len(URLS))
    lats = sorted(r['latency_ms'] for r in ok)
    b = [boiler_metrics(r['markdown']) for r in ok]
    print('median latency', statistics.median(lats), 'p90', lats[int(0.9 * (len(lats) - 1))])
    print('median chars', statistics.median(x['chars'] for x in b))
    print('median boilerplate %', round(statistics.median(x['boilerplate_pct'] for x in b), 2))


if __name__ == '__main__':
    a = run(LOCAL, 'local')
    summarize('local', a)
    b = run(FAST, 'fast')
    summarize('fast', b)
    pairs = [(a[i], b[i]) for i in range(len(URLS))
             if a[i] and b[i] and a[i].get('ok') and b[i].get('ok')]
    jac, longer, shorter, lc, fc, tie = [], 0, 0, 0, 0, 0
    for x, y in pairs:
        bx, by = boiler_metrics(x['markdown']), boiler_metrics(y['markdown'])
        jac.append(len(bx['words'] & by['words']) / max(1, len(bx['words'] | by['words'])))
        if bx['chars'] > 1.1 * by['chars']:
            longer += 1
        elif by['chars'] > 1.1 * bx['chars']:
            shorter += 1
        d = bx['boilerplate_pct'] - by['boilerplate_pct']
        if abs(d) < 0.5:
            tie += 1
        elif d < 0:
            lc += 1
        else:
            fc += 1
    print('both ok', len(pairs), 'jaccard median', round(statistics.median(jac), 3))
    print('local >10% longer', longer, 'local >10% shorter', shorter)
    print('boilerplate: local cleaner', lc, 'fast cleaner', fc, 'tie', tie)
