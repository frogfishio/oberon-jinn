#!/bin/sh
set -eu
compiler=$1 scratch=$2 page=$3 sdk=$4 fonts=$5 expected=$6 package=$7 profile=$8 installed=$9 allocator=${10}
case "$allocator" in native|arena) heap="--heap $allocator";; *) echo "invalid allocator" >&2; exit 2;; esac
case "$profile" in debug) opt=;; optimized) opt=-O;; *) echo 'invalid profile' >&2; exit 2;; esac
sh tests/sdk-pin.sh "$sdk"
sh tests/generated-check.sh "$compiler" "$page" "$package" "$scratch" "$installed" setup
# These two external, licensed drivers explicitly release their generated page and IDs.
grep -F 'Page.Free(page)' "$scratch/app/src/main.ob" >/dev/null
grep -F 'Rt.IdsFree(ids)' "$scratch/app/src/main.ob" >/dev/null
[ -f "$fonts/NotoSans-Regular.ttf" ] && [ -f "$fonts/NotoSans-Bold.ttf" ]
sha256sum "$fonts/NotoSans-Regular.ttf" "$fonts/NotoSans-Bold.ttf" "$expected"
# opt is deliberately either one flag or empty.
# shellcheck disable=SC2086
"$compiler" build "$scratch/app" $opt $heap --object "$sdk/lib/libjinn.so" --crt -lm -lc --heap-stats -o "$scratch/replay.bin"
sha256sum "$compiler" "$scratch/replay.bin"
LD_LIBRARY_PATH="$sdk/lib" "$scratch/replay.bin" "$fonts" >"$scratch/actual.jsonl" 2>"$scratch/heap.log"
cat "$scratch/heap.log"
awk 'BEGIN { ok=0; bad=0 } { for (i=1;i<=NF;i++) if ($i ~ /^live_records=/) { if ($i == "live_records=0") ok=1; else bad=1 } } END { exit !(ok && !bad) }' "$scratch/heap.log"
if ! cmp -s "$expected" "$scratch/actual.jsonl"; then
  detail=$(cmp -l "$expected" "$scratch/actual.jsonl" 2>/dev/null | head -n 1 || true)
  if [ -n "$detail" ]; then
    set -- $detail
    byte=$1
  else
    left=$(wc -c < "$expected"); right=$(wc -c < "$scratch/actual.jsonl")
    if [ "$left" -lt "$right" ]; then byte=$((left + 1)); else byte=$((right + 1)); fi
    detail="EOF at byte $byte (expected length $left, actual length $right)"
  fi
  before=$((byte - 1))
  # Line is the event number; offset is one-based within that patch line.
  event=$(head -c "$before" "$expected" | wc -l)
  event=$((event + 1))
  offset=$(head -c "$before" "$expected" | LC_ALL=C awk 'END { print length($0)+1 }')
  [ -n "$offset" ] || offset=1
  if [ "$before" -gt 0 ]; then
    last=$(head -c "$before" "$expected" | tail -c 1 | od -An -tu1 | tr -d ' ')
    [ "$last" != 10 ] || offset=1
  fi
  printf 'first difference: event=%s patch_byte=%s file_byte=%s (%s)\n' "$event" "$offset" "$byte" "$detail" >&2
  exit 1
fi
echo 'reference replay: byte-identical, cleanup complete'
