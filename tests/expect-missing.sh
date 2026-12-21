#!/bin/sh
set -u
"$1" check "$2" >"$3" 2>&1
code=$?
cat "$3"
[ "$code" -eq 1 ] || exit 1
grep -F 'Rt.Interface4 is private or unknown' "$3" >/dev/null || exit 1
