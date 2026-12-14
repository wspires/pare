#!/usr/bin/env bash
# The session assets/demo.gif shows. record.sh runs it under asciinema;
# it "types" each command, then runs it for real. Expects $HOME/shop
# (this directory's shop/ with a venv holding pytest) and pare on $PATH.
set -u
cd ~/shop || exit 1
export PATH="$HOME/shop/.venv/bin:$HOME/bin:/usr/bin:/bin"
P=$'\e[1;34m~/shop\e[0m $ '
type_line() { # text, colour
  printf '%s%s' "$P" "$2"
  local s="$1" i
  for ((i = 0; i < ${#s}; i++)); do printf '%s' "${s:i:1}"; sleep 0.035; done
  printf '\e[0m'; sleep 0.5; echo
}
run() { type_line "$1" ""; eval "$1"; }
note() { type_line "# $1" $'\e[2m'; sleep 0.8; }

# The size of the raw run, for the note after it (pare's own estimate: 2 bytes a token).
raw_out=$(pytest -v tests/ 2>&1)
lines=$(printf '%s\n' "$raw_out" | wc -l)
ktok=$(( ($(printf '%s\n' "$raw_out" | wc -c) / 2 + 500) / 1000 ))

sleep 0.6
run "pytest -v tests/"
sleep 2.2
note "$lines lines, ~${ktok}k tokens of context for an agent. Now through pare:"
clear
run "pare -- pytest -v tests/"
sleep 8
# shellcheck disable=SC2012 # run files are named by hex digits
raw=$(ls -t ~/.cache/pare/runs/*.log | head -1)
from=$(grep -n '_ test_ship_quote_latam _' "$raw" | cut -d: -f1)
to=$(grep -n '^shop/cart.py:[0-9]*: KeyError' "$raw" | cut -d: -f1)
note "the raw output is kept; any part of it is one command away:"
run "pare --since $from --until $to < ${raw/#$HOME/\~}"
sleep 5
