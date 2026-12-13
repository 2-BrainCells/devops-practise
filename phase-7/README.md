# Phase 7 practice files

| File | Exercise |
| --- | --- |
| `load.js` | Level 2 load test with k6 (or use `hey -z 1m -c 10 http://localhost:8000/slow`) |
| `break-it.sh` | Level 3 "Timed incident": breaks one thing at random |
| `postmortem-template.md` | Session 5 and Level 3: fill in after every drill |

PromQL drills, Level 1 (answers in `../../solutions/hello-ops/monitoring/prometheus/rules/hello-ops.yml`):

1. Requests per second over the last 5 minutes
2. Share of requests returning 5xx
3. 95th-percentile latency

Error budget arithmetic for a 99.5% SLO over 30 days: 30 × 24 × 60 = 43,200 minutes; 0.5% of that is **216 minutes** of full outage allowed per month.
