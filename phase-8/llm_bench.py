#!/usr/bin/env python3
"""Phase 8 Level 3 "LLM preview": benchmark a small local model served by Ollama.

    ollama pull llama3.2:1b          # or any small model your RAM allows
    python3 llm_bench.py --model llama3.2:1b --runs 10

Reports tokens per second, p50/p95 latency and a rough cost per 1,000
requests on a rented GPU. Standard library only.

Ollama's /api/generate (stream=false) returns eval_count (output tokens) and
eval_duration (nanoseconds), so tokens/s = eval_count / eval_duration * 1e9.
"""

import argparse
import json
import statistics
import time
import urllib.request

PROMPTS = [
    "Explain what a Kubernetes readiness probe is in two sentences.",
    "Give three causes of a 502 Bad Gateway error.",
    "What is model drift? Answer in one paragraph.",
    "Summarise what CI/CD means in plain English, in three sentences.",
]


def generate(url: str, model: str, prompt: str, max_tokens: int) -> dict:
    body = json.dumps({"model": model, "prompt": prompt, "stream": False, "options": {"num_predict": max_tokens}})
    headers = {"Content-Type": "application/json"}
    req = urllib.request.Request(f"{url}/api/generate", data=body.encode(), headers=headers)
    start = time.perf_counter()
    with urllib.request.urlopen(req, timeout=300) as resp:  # noqa: S310
        data = json.loads(resp.read())
    data["wall_seconds"] = time.perf_counter() - start
    return data


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--url", default="http://localhost:11434")
    p.add_argument("--model", default="llama3.2:1b")
    p.add_argument("--runs", type=int, default=10)
    p.add_argument("--max-tokens", type=int, default=200)
    p.add_argument("--gpu-cost-per-hour", type=float, default=0.50, help="USD, check your provider's current price")
    args = p.parse_args()

    print(f"warming up {args.model} (first call loads it into memory)...")
    generate(args.url, args.model, "hi", 5)

    latencies, tps, out_tokens = [], [], []
    for i in range(args.runs):
        r = generate(args.url, args.model, PROMPTS[i % len(PROMPTS)], args.max_tokens)
        latencies.append(r["wall_seconds"])
        out_tokens.append(r["eval_count"])
        tps.append(r["eval_count"] / r["eval_duration"] * 1e9)
        print(f"run {i + 1:>2}: {r['wall_seconds']:.2f}s, {r['eval_count']} tokens, {tps[-1]:.1f} tok/s")

    latencies.sort()
    p95 = latencies[max(0, round(0.95 * len(latencies)) - 1)]
    mean_latency = statistics.mean(latencies)
    # One request at a time: requests/hour = 3600 / mean latency.
    cost_per_1k = args.gpu_cost_per_hour / (3600 / mean_latency) * 1000

    print()
    print(f"tokens/s       mean {statistics.mean(tps):.1f}")
    print(f"latency        p50 {statistics.median(latencies):.2f}s   p95 {p95:.2f}s")
    print(f"output tokens  mean {statistics.mean(out_tokens):.0f}")
    print(f"est. cost      ${cost_per_1k:.3f} per 1,000 requests at ${args.gpu_cost_per_hour}/h, one request at a time")
    print("Memory: check `ollama ps` (and `free -h`) while it runs.")


if __name__ == "__main__":
    main()
