// Phase 7 Level 2: load test with k6 (https://k6.io).
//   k6 run load.js
//   k6 run -e BASE=http://hello.local load.js     # against Kubernetes
// Watch p95 latency and traffic on the Grafana dashboard while it runs.
import http from "k6/http";
import { check, sleep } from "k6";

const BASE = __ENV.BASE || "http://localhost:8000";

export const options = {
  stages: [
    { duration: "30s", target: 10 },  // ramp up to 10 virtual users
    { duration: "1m", target: 10 },   // hold
    { duration: "30s", target: 30 },  // spike
    { duration: "30s", target: 0 },   // ramp down
  ],
  thresholds: {
    http_req_failed: ["rate<0.01"],      // under 1% errors
    http_req_duration: ["p(95)<1500"],   // p95 under 1.5 s (the /slow route pulls this up)
  },
};

const body = JSON.stringify({ sepal_length: 5.9, sepal_width: 3.0, petal_length: 5.1, petal_width: 1.8 });
const params = { headers: { "Content-Type": "application/json" } };

export default function () {
  check(http.get(`${BASE}/`), { "root 200": (r) => r.status === 200 });
  check(http.post(`${BASE}/predict`, body, params), { "predict 200": (r) => r.status === 200 });
  if (Math.random() < 0.2) {
    http.get(`${BASE}/slow`);
  }
  sleep(0.5);
}
