#!/bin/sh
# Check an external generated page using the verified, cold-installed package.
set -eu
compiler=$1 page=$2 package=$3 scratch=$4 installed=$5
case "$compiler:$page:$package:$scratch:$installed" in /*:/*:/*:/*:/*) ;; *) echo 'absolute paths required' >&2; exit 2;; esac
[ -f "$page/src/main.ob" ] && [ -d "$page/src/gen" ] || { echo 'missing generated page' >&2; exit 1; }
[ -f "$page/src/Jinn.Rt.ob" ] || { echo 'expected original runtime absent' >&2; exit 1; }
cmp "$page/src/Jinn.Rt.ob" "$package/src/Jinn/Rt.ob"
cmp "$installed/packages/@oberon/jinn/src/Jinn/Rt.ob" "$package/src/Jinn/Rt.ob"
(cd "$installed" && gritpack verify)
grep -R -F 'Rt.Interface1' "$page/src/gen" >/dev/null || { echo 'generated Interface1 marker absent' >&2; exit 1; }
[ ! -e "$scratch/app" ] && [ ! -L "$scratch/app" ] || { echo "scratch/app already exists" >&2; exit 1; }
cp -R "$installed" "$scratch/app"
rm -rf "$scratch/app/src"
cp -R "$page/src" "$scratch/app/src"
rm "$scratch/app/src/Jinn.Rt.ob"
# The external check-only wrappers omit freeing ids. Correct only their private copy.
if grep -F 'Rt.IdsInit(ids,' "$scratch/app/src/main.ob" >/dev/null && ! grep -F 'Rt.IdsFree(ids)' "$scratch/app/src/main.ob" >/dev/null; then
  [ "$(grep -c '^  Page.Free(c)$' "$scratch/app/src/main.ob")" -eq 1 ] || { echo 'unknown wrapper cleanup site' >&2; exit 1; }
  sed 's/^  Page.Free(c)$/  Page.Free(c); Rt.IdsFree(ids)/' "$scratch/app/src/main.ob" > "$scratch/main.corrected"
  mv "$scratch/main.corrected" "$scratch/app/src/main.ob"
  echo 'private adapter: added Rt.IdsFree(ids) after Page.Free(c); upstream wrapper omits it'
fi
if find "$scratch/app/src" -type f \( -name 'Jinn.Rt.ob' -o -path '*/Jinn/Rt.ob' \) | grep .; then
  echo 'shadow runtime in generated application' >&2; exit 1
fi
(cd "$page" && find src -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum) > "$scratch/generated-inputs.sha256"
sha256sum "$compiler" "$package/src/Jinn/Rt.ob" "$scratch/app/gritpack.lock"
if [ "${6:-check}" = setup ]; then exit 0; fi
"$compiler" check "$scratch/app"
echo 'generated check: pass (cold-installed runtime)'
