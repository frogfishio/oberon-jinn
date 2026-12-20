#!/bin/sh
set -eu
sdk=$1 exe=$2 log=$3
if LD_LIBRARY_PATH="$sdk/lib" "$exe" 2>"$log"; then
  :
else
  status=$?
  cat "$log" >&2
  exit "$status"
fi
cat "$log"
awk 'BEGIN { ok=0; bad=0 } { for (i=1;i<=NF;i++) if ($i ~ /^live_records=/) { if ($i == "live_records=0") ok=1; else bad=1 } } END { exit !(ok && !bad) }' "$log"
