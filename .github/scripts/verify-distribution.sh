#!/usr/bin/env bash
set -euo pipefail
work=$(mktemp -d)
pid=''
cleanup() {
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  rm -rf "$work"
}
trap cleanup EXIT
archive=$(find build/distributions -maxdepth 1 -name '*.tar' -print -quit)
[[ -n "$archive" ]]
tar -xf "$archive" -C "$work"
launcher=$(find "$work" -type f -path '*/bin/*' ! -name '*.bat' -print -quit)
[[ -n "$launcher" ]]
PORT=18080 "$launcher" > "$work/demo.log" 2>&1 &
pid=$!
if ! curl --fail --silent --show-error --max-time 2 --retry 30 --retry-connrefused --retry-delay 1 http://127.0.0.1:18080/health > "$work/health.json"; then
  cat "$work/demo.log"
  exit 1
fi
python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))["status"] == "ok"' "$work/health.json"
echo 'The packaged distribution starts and serves a healthy response.'
