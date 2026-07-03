#!/usr/bin/env bash
# Runs each task 3 times and prints the cache status after each run.
# Expected: run 3 of BOTH cases hits, because the removed file is excluded.
# Actual:   the readdir case MISSES on run 3 ("Removed assets/generated.txt").
set -euo pipefail
VP=./node_modules/.bin/vp

status() {
  python3 - <<'PY'
import json, glob
f = sorted(glob.glob("node_modules/.vite/task-cache/v*/last-summary.json"))
d = json.load(open(f[-1]))
for t in d["tasks"]:
    r = t["result"]; s = json.dumps(r)
    if "CacheHit" in s[:40]:
        tag = "HIT"
    else:
        i = s.find("cache_status")
        tag = "MISS " + s[i+15:i+90]
    print(f"    {t['task_name']}: {tag}")
PY
}

run_case() {
  local task="$1" artifact="$2"
  echo "### task: $task"
  rm -rf node_modules/.vite/task-cache "$artifact"
  "$VP" run "$task" >/dev/null 2>&1; echo "  run 1 (cold):"; status
  "$VP" run "$task" >/dev/null 2>&1; echo "  run 2 (unchanged, expect HIT):"; status
  rm -f "$artifact"
  "$VP" run "$task" >/dev/null 2>&1; echo "  run 3 (removed the excluded artifact, expect HIT):"; status
  echo
}

run_case readdir-case      assets/generated.txt
run_case direct-path-case  direct.txt
