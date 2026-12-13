# Phase 4 practice files

| File | Exercise |
| --- | --- |
| `broken/Dockerfile.bad-cmd`, `Dockerfile.missing-env`, `Dockerfile.localhost` + `broken/app.py` | Level 3 "Exits right away": build each from the `broken/` folder and fix it |
| `broken/compose-localhost.yml` | Level 3 "Can't reach the other container" |

Tools to use, in this order: `docker ps -a` (exit code), `docker logs <name>`, `docker inspect <name>` (Config.Cmd, Config.Env, State), and `docker run -it --entrypoint sh <image>` to look around inside.

"Out of memory": run `hello-ops` with `-e CHAOS_ENABLED=true --memory 150m`, call `curl "localhost:8000/chaos/memory?mb=200"`, then:

```bash
docker inspect hello-ops --format '{{.State.OOMKilled}} {{.State.ExitCode}}'   # true 137
```

"Scan and harden": `docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy image hello-ops:dev`

Answers: `../../solutions/phase-4-docker/answers.md`, plus `../../solutions/hello-ops/Dockerfile` and `docker-compose.yml`.
