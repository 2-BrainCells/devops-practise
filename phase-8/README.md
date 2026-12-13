# Phase 8 practice files

| File | Exercise |
| --- | --- |
| `send_traffic.py` | Level 3 "Detect drift": normal traffic, then `--shift 1.5`, and watch PSI pass 0.2 |
| `llm_bench.py` | Level 3 "LLM preview": tokens/s, p95 latency and cost per 1,000 requests with Ollama |

Drift drill end to end, with the app running in Docker (`make up` from `hello-ops`):

```bash
python3 send_traffic.py --count 300               # baseline
make drift                                        # all features "ok"
python3 send_traffic.py --count 300 --shift 1.5   # the world changes
make drift                                        # exit code 2, features flagged DRIFT
```

On the monitoring stack, the `ModelInputDrift` alert fires after 10 minutes of shifted traffic.

Answers: `../../solutions/hello-ops/ml/`, `app/drift.py`, `.github/workflows/retrain.yml`.
