#!/usr/bin/env bash
# Phase 3 Level 3 "Find the bad commit": builds a repo with 20 commits where
# one of them silently breaks /health. Find it with git bisect.
#
#   bash make-bisect-repo.sh ~/bisect-lab
#   cd ~/bisect-lab
#   pip install fastapi httpx pytest      # if not installed
#   pytest -q                             # fails on the latest commit
#   git bisect start HEAD <first-commit>  # bad, then good
#   git bisect run pytest -q
#   git bisect reset

set -euo pipefail

dir="${1:-$HOME/bisect-lab}"
rm -rf "$dir"
mkdir -p "$dir"
cd "$dir"
git init -q -b main

cat > app.py <<'EOF'
from fastapi import FastAPI

app = FastAPI()
VERSION = 0


@app.get("/health")
def health():
    return {"status": "ok"}
EOF

cat > test_app.py <<'EOF'
from fastapi.testclient import TestClient

from app import app


def test_health():
    r = TestClient(app).get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}
EOF

git add . && git commit -qm "initial app with /health"

# Pick the bad commit at random so you can't guess it.
bad=$(( (RANDOM % 18) + 2 ))
for i in $(seq 1 20); do
  sed -i "s/^VERSION = .*/VERSION = $i/" app.py
  if [[ $i -eq $bad ]]; then
    sed -i 's/{"status": "ok"}/{"status": "okay"}/' app.py   # the silent break
  fi
  echo "change $i" >> CHANGELOG
  git add . && git commit -qm "tweak: change $i"
done

echo "Repo ready in $dir with $(git rev-list --count HEAD) commits."
echo "First (good) commit: $(git rev-list --max-parents=0 HEAD)"
