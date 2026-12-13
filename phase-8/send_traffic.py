#!/usr/bin/env python3
"""Phase 8 Level 3: send realistic or drifted traffic to /predict.

    python3 send_traffic.py                       # 300 normal requests
    python3 send_traffic.py --shift 1.5           # every feature x1.5: clear drift
    python3 send_traffic.py --shift 1.1 --only petal_length   # subtle, one feature
    python3 send_traffic.py --url http://hello.local --count 1000

Normal traffic resamples real Iris flowers, so drift scores stay low (PSI
under about 0.15 for 300 requests). --shift multiplies features to simulate
the world changing (a new sensor, a new customer group) while the code stays
the same. Watch the `model_feature_psi` panel and the prediction-mix panel.

Run it from the hello-ops virtualenv: it uses scikit-learn's bundled Iris data.
"""

import argparse
import json
import random
import time
import urllib.request

from sklearn.datasets import load_iris

FEATURES = ["sepal_length", "sepal_width", "petal_length", "petal_width"]


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--url", default="http://localhost:8000")
    p.add_argument("--count", type=int, default=300)
    p.add_argument("--shift", type=float, default=1.0)
    p.add_argument("--only", choices=FEATURES, help="shift just this feature")
    p.add_argument("--delay", type=float, default=0.02, help="seconds between requests")
    p.add_argument("--seed", type=int, default=1)
    args = p.parse_args()

    rows = load_iris().data.tolist()
    rng = random.Random(args.seed)
    counts: dict[str, int] = {}
    errors = 0
    for _ in range(args.count):
        values = rng.choice(rows)
        body = {
            f: round(v * args.shift, 1) if args.only in (None, f) else v
            for f, v in zip(FEATURES, values, strict=True)
        }
        req = urllib.request.Request(
            f"{args.url}/predict", data=json.dumps(body).encode(), headers={"Content-Type": "application/json"}
        )
        try:
            with urllib.request.urlopen(req, timeout=5) as resp:  # noqa: S310
                label = json.loads(resp.read())["prediction"]
                counts[label] = counts.get(label, 0) + 1
        except Exception:
            errors += 1
        time.sleep(args.delay)
    print(f"sent {args.count}, errors {errors}, prediction mix: {counts}")


if __name__ == "__main__":
    main()
