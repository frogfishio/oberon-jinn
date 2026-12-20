#!/bin/sh
# Build and run a historical generated mount/free wrapper against the installed runtime.
set -eu
[ "$#" -eq 8 ] || { echo 'expected compiler scratch sdk page installed package allocator profile' >&2; exit 2; }
compiler=$1 scratch=$2 sdk=$3 page=$4 installed=$5 package=$6 allocator=$7 profile=$8
case "$compiler:$scratch:$sdk:$page:$installed:$package" in
  /*:/*:/*:/*:/*:/*) ;;
  *) echo 'absolute paths required' >&2; exit 2;;
esac
case "${page##*/}" in
  lesson-01-first-app|lesson-02-actions|lesson-03-text-entry|lesson-04-choices|trip-planner) ;;
  *) echo 'unsupported historical mount wrapper' >&2; exit 2;;
esac
case "$allocator" in native|arena) ;; *) echo 'invalid allocator' >&2; exit 2;; esac
case "$profile" in debug|optimized) ;; *) echo 'invalid profile' >&2; exit 2;; esac
[ -d "$scratch" ] && [ ! -e "$scratch/app" ] || { echo 'existing scratch directory with fresh app required' >&2; exit 1; }
sh tests/sdk-pin.sh "$sdk"
sh tests/generated-check.sh "$compiler" "$page" "$package" "$scratch" "$installed" setup
main=$scratch/app/src/main.ob
# generated-check edits only a private copy. Refuse a changed or duplicate cleanup.
[ "$(grep -oF 'Rt.IdsInit(ids,' "$main" | wc -l)" -eq 1 ] || { echo 'unexpected ID initialization' >&2; exit 1; }
[ "$(grep -oF 'Page.Free(' "$main" | wc -l)" -eq 1 ] || { echo 'unexpected page cleanup' >&2; exit 1; }
[ "$(grep -oF 'Rt.IdsFree(' "$main" | wc -l)" -eq 1 ] || { echo 'unexpected ID cleanup' >&2; exit 1; }
[ "$(grep -c '^  Page.Free(c); Rt.IdsFree(ids)$' "$main" || true)" -eq 1 ] || { echo 'unexpected cleanup order' >&2; exit 1; }
set -- build "$scratch/app" --object "$sdk/lib/libjinn.so" --crt -lm -lc --heap "$allocator" --heap-stats -o "$scratch/mount.bin"
if [ "$profile" = optimized ]; then set -- "$@" -O; fi
"$compiler" "$@"
sha256sum "$compiler" "$sdk/lib/libjinn.so" "$scratch/mount.bin"
if LD_LIBRARY_PATH="$sdk/lib" "$scratch/mount.bin" >"$scratch/mount.out" 2>"$scratch/heap.log"; then
  :
else
  status=$?; cat "$scratch/heap.log" >&2; exit "$status"
fi
[ ! -s "$scratch/mount.out" ] || { echo 'unexpected wrapper output' >&2; exit 1; }
cat "$scratch/heap.log"
awk 'BEGIN { ok=0; bad=0 } { for (i=1;i<=NF;i++) if ($i ~ /^live_records=/) { if ($i == "live_records=0") ok=1; else bad=1 } } END { exit !(ok && !bad) }' "$scratch/heap.log"
echo 'historical mount/free: pass (installed runtime, one cleanup, zero live records)'
