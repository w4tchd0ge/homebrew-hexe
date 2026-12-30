#!/usr/bin/env bash
# Uses HEXE like a new user: starts the example project in a terminal, presses keys,
# sends one request through the proxy, quits. Screens are saved as text in $OUT.
set -uo pipefail
HEXE=${HEXE:-hexe} OUT=${OUT:-screens} S=hexe-smoke fails=0
mkdir -p "$OUT"
tmux kill-session -t "$S" 2>/dev/null
tmux new-session -d -s "$S" -x 160 -y 45 "$HEXE --example ${HEXE_ARGS:-}; echo \"exit code \$?\"; sleep 60"

# expect <name> <text>: waits up to 20 s for the text, saves the screen either way.
expect() {
  local i
  for i in $(seq 1 40); do
    tmux capture-pane -pt "$S" > "$OUT/$1.txt" 2>/dev/null
    if grep -qF -- "$2" "$OUT/$1.txt"; then echo "ok    $1"; return; fi
    sleep 0.5
  done
  echo "FAIL  $1: no \"$2\" on screen"; cat "$OUT/$1.txt"; fails=$((fails + 1))
}
key() { sleep 1; tmux send-keys -t "$S" "$@"; }

expect 1-traffic "flows"
key Escape
key C-g;    expect 2-go-menu "Go to"
key m;      expect 3-map "Map"
key C-g;    expect 4-go-menu-again "Go to"
key t;      expect 5-traffic-again "flows"
key C-r;    expect 6-sent-to-recast "Sent to Recast"
key C-g; sleep 1; key r; expect 7-recast "▶ Cast"
key C-g; sleep 1; key t; expect 8-traffic "flows"

code=$(curl -s --noproxy '' -x "http://127.0.0.1:8080" -o "$OUT/page.html" -w '%{http_code}' -m 20 http://127.0.0.1:9000/smoke-test-page)
if [ "$code" = 404 ] || [ "$code" = 200 ]; then echo "ok    proxy answered with $code"; else echo "FAIL  proxy: got $code"; fails=$((fails + 1)); fi
key C-g; sleep 1; key t; expect 9-proxied-request "/smoke-test-page"

key C-q; sleep 1; tmux capture-pane -pt "$S" > "$OUT/10-quit.txt"
grep -q "exit code" "$OUT/10-quit.txt" || key Enter
expect 11-clean-exit "exit code 0"
tmux kill-session -t "$S" 2>/dev/null
echo "$fails failed"; exit "$fails"
