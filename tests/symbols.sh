#!/bin/sh
set -eu
lib=$1 source=$2 scratch=$3
# External names may wrap across lines. fmod belongs to libm, not the SDK.
awk '/^EXTERN "C" PROCEDURE/ { inDecl=1 } inDecl { line=line " " $0; if (index($0,"[\"") > 0) { sub(/^.*\[\"/,"",line); sub(/\"\].*$/,"",line); if (line != "fmod") print line; line=""; inDecl=0 } }' "$source" | LC_ALL=C sort -u > "$scratch/required-symbols.txt"
[ -s "$scratch/required-symbols.txt" ]
nm -D --defined-only "$lib" | awk '{ sub(/@.*/,"",$NF); print $NF }' | LC_ALL=C sort -u > "$scratch/exported-symbols.txt"
missing=$(comm -23 "$scratch/required-symbols.txt" "$scratch/exported-symbols.txt")
[ -z "$missing" ] || { printf 'missing SDK symbols:\n%s\n' "$missing" >&2; exit 1; }
printf 'runtime symbols: %s present\n' "$(wc -l < "$scratch/required-symbols.txt")"
