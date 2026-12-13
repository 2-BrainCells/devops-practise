# Phase 3 practice files

| File | Exercise |
| --- | --- |
| `make-conflict-repo.sh` | Session 2: resolve a merge conflict, then the same with rebase |
| `make-bisect-repo.sh` | Level 3 "Find the bad commit" with `git bisect run` |

Level 3 "Recover lost work" needs no file:

```bash
git commit --allow-empty -m "precious work"
git reset --hard HEAD~1        # gone from the log...
git reflog                     # ...but listed here, e.g. "abc1234 HEAD@{1}: commit: precious work"
git reset --hard abc1234       # back
```

Level 3 "Leak check": use this obviously fake key (AWS's documented example format), never a real one:
`AKIAIOSFODNN7EXAMPLE`.

Answers: `../../solutions/hello-ops/` (`Makefile`, `pyproject.toml`, `tests/`, `.github/workflows/`).
