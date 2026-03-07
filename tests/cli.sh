#!/usr/bin/env bash
set -eu
bin=.lake/build/bin/pulsecheck
a=examples/baseline.json
b=examples/changed.json
d=examples/duplicate.json
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
expect() {
  local status=$1 output=$2 got=0
  shift 2
  "$bin" "$@" > "$tmp/out" 2> "$tmp/err" || got=$?
  if [[ $got != "$status" || $(cat "$tmp/out") != "$output" ]]; then
    echo "unexpected result ($got) for $*" >&2
    cat "$tmp/out" "$tmp/err" >&2
    exit 1
  fi
}
expect 0 alarm eval "$a" 850
expect 1 'first difference at 850: alarm -> warn' diff "$a" "$b"
expect 0 equivalent diff "$a" "$d"
expect 0 'individually removable rules (1-based): [1, 2]' lint "$d"
"$bin" prune "$d" > "$tmp/clean.json"
expect 0 equivalent diff "$a" "$tmp/clean.json"
expect 0 'individually removable rules (1-based): []' lint "$tmp/clean.json"
expect 2 '' eval "$a" -1
for bad in '{' '{"fallback":"bad","rules":[]}' '{"fallback":"warn","rules":[{"lo":4,"hi":4,"level":"alarm"}]}'; do
  echo "$bad" > "$tmp/bad.json"
  expect 2 '' lint "$tmp/bad.json"
  test -s "$tmp/err"
done
echo 'CLI checks passed'
