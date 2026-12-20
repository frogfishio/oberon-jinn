#!/bin/sh
# Replace one literal site in a disposable source; never rewrite on mismatch.
set -eu
file=$1 old=$2 new=$3
tmp=$file.mutating
trap 'rm -f "$tmp"' EXIT HUP INT TERM
awk -v old="$old" -v new="$new" '{ p=index($0,old); if (p) { n++; $0=substr($0,1,p-1) new substr($0,p+length(old)); if (index(substr($0,p+length(new)),old)) n++ } print } END { if (n != 1) exit 1 }' "$file" >"$tmp"
mv "$tmp" "$file"
trap - EXIT HUP INT TERM
