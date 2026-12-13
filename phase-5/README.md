# Phase 5 practice files: broken pods

```bash
kubectl create namespace practice        # if it doesn't exist yet
kubectl apply -f broken/01-imagepull.yaml
kubectl -n practice get pods -w
```

Apply one file at a time. Start a timer: the "done when" target is under 10 minutes each. Use only:

```bash
kubectl -n practice get pods -o wide
kubectl -n practice describe pod <name>       # read the Events at the bottom first
kubectl -n practice logs <name> [--previous]  # --previous = the crashed container's output
kubectl -n practice get events --sort-by=.lastTimestamp
```

| File | Symptom you'll see |
| --- | --- |
| `01-imagepull.yaml` | `ErrImagePull` then `ImagePullBackOff` |
| `02-crashloop.yaml` | `CrashLoopBackOff`, restarts climbing |
| `03-oom.yaml` | `OOMKilled`, then `CrashLoopBackOff` |
| `04-no-endpoints.yaml` | Pods Running, Service reaches nothing |
| `05-pending.yaml` | `Pending` forever |
| `06-never-ready.yaml` | Running but `0/1` ready |

Clean up: `kubectl delete -f broken/`

Answers: `../../solutions/phase-5-kubernetes/answers.md`.
