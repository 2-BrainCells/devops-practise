#!/usr/bin/env bash
# Phase 3, session 2: a repo with two branches that edit the same line.
#
#   bash make-conflict-repo.sh ~/conflict-lab
#   cd ~/conflict-lab
#   git merge feature/formal-greeting     # CONFLICT
#   git status                            # read what it tells you
#   # edit greeting.txt: remove the <<<<<<< ======= >>>>>>> markers, keep what you want
#   git add greeting.txt && git commit
#
# Then reset and try the same thing with rebase:
#   git reset --hard ORIG_HEAD
#   git switch feature/formal-greeting && git rebase main

set -euo pipefail

dir="${1:-$HOME/conflict-lab}"
rm -rf "$dir"
mkdir -p "$dir"
cd "$dir"
git init -q -b main

echo "Hello from hello-ops" > greeting.txt
git add . && git commit -qm "add greeting"

git switch -qc feature/formal-greeting
echo "Good evening from hello-ops" > greeting.txt
git commit -qam "make the greeting formal"

git switch -q main
echo "Hey there from hello-ops!" > greeting.txt
git commit -qam "make the greeting casual"

echo "Ready. On main; now run: git merge feature/formal-greeting"
