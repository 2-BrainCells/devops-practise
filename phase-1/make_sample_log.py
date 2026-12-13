#!/usr/bin/env python3
"""Phase 1 Level 2: generate a realistic nginx/Apache access log to analyse.

    python3 make_sample_log.py > access.log            # 5,000 lines
    python3 make_sample_log.py --lines 50000 > big.log

Uses the "combined" log format. A few IPs are much busier than the rest and
one path fails more than the others, so there's something to find.
"""

import argparse
import random
from datetime import datetime, timedelta, timezone

PATHS = ["/", "/login", "/api/orders", "/api/users", "/static/app.js", "/static/style.css", "/health", "/api/report"]
AGENTS = ["Mozilla/5.0 (X11; Linux x86_64)", "curl/8.5.0", "Mozilla/5.0 (iPhone)", "python-requests/2.32"]


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--lines", type=int, default=5000)
    p.add_argument("--seed", type=int, default=7)
    args = p.parse_args()
    rng = random.Random(args.seed)

    busy = [f"203.0.113.{i}" for i in (10, 25, 77)]
    ips = busy * 30 + [f"198.51.100.{rng.randint(1, 254)}" for _ in range(200)]
    t = datetime(2026, 12, 10, 9, 0, 0, tzinfo=timezone(timedelta(hours=5, minutes=30)))

    for _ in range(args.lines):
        t += timedelta(milliseconds=rng.randint(5, 900))
        path = rng.choices(PATHS, weights=[20, 8, 15, 10, 15, 15, 10, 7])[0]
        method = "POST" if path in ("/login", "/api/orders") and rng.random() < 0.5 else "GET"
        # /api/report is the flaky one.
        r = rng.random()
        if path == "/api/report" and r < 0.25:
            status = rng.choice([500, 502, 504])
        elif r < 0.02:
            status = 500
        elif r < 0.07:
            status = 404
        elif r < 0.09:
            status = 401
        else:
            status = 200
        size = rng.randint(200, 50000) if status == 200 else rng.randint(100, 600)
        ts = t.strftime("%d/%b/%Y:%H:%M:%S %z")
        print(f'{rng.choice(ips)} - - [{ts}] "{method} {path} HTTP/1.1" {status} {size} "-" "{rng.choice(AGENTS)}"')


if __name__ == "__main__":
    main()
