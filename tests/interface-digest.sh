#!/bin/sh
# Reuse the external generator's own normalizer only in disposable scratch.
set -eu
upstream=$1 runtime=$2 scratch=$3
case "$upstream:$runtime:$scratch" in /*:/*:/*) ;; *) exit 2;; esac
sha256sum "$upstream" "$runtime"
awk '/^fn strip_oberon\(/ {copy=1} /^\/\/\/ C source/ {copy=0} copy' "$upstream" > "$scratch/normalize.rs"
awk '/^fn rt_interface_text\(/ {copy=1} /^\/\/\/ SHA-256/ {copy=0} copy' "$upstream" >> "$scratch/normalize.rs"
cat >> "$scratch/normalize.rs" <<'RUST'
fn main() {
    let name = std::env::args().nth(1).expect("runtime path");
    let src = std::fs::read_to_string(name).expect("runtime source");
    print!("{}", rt_interface_text(&src));
}
RUST
rustc --edition=2021 "$scratch/normalize.rs" -o "$scratch/normalize"
"$scratch/normalize" "$runtime" > "$scratch/interface.txt"
printf '%s  %s\n' 3bf2060c96192f47e9b5a0c1df4d119f3aed2a57914508588e3cda8e504f3c63 "$scratch/interface.txt" | sha256sum -c -
# Verify each earlier declaration set independently, then ensure it is still
# present verbatim in the current normalized declarations.
fixtures=$(CDPATH= cd -- "$(dirname -- "$0")/interface/normalized" && pwd)
printf '%s  %s\n' d48f49926754d42b70fd17544e24bf9d579dc0b312de4843f47236d58517efa4 "$fixtures/interface1.txt" | sha256sum -c -
printf '%s  %s\n' cbdef01b9a9962d6f536bf3ab218eb1d12bcbb9b0cdad39ba5490cdfb865aa36 "$fixtures/interface2.txt" | sha256sum -c -
grep -F -x -f "$fixtures/interface1.txt" "$scratch/interface.txt" > "$scratch/interface1.txt"
grep -F -x -f "$fixtures/interface2.txt" "$scratch/interface.txt" > "$scratch/interface2.txt"
printf '%s  %s\n' d48f49926754d42b70fd17544e24bf9d579dc0b312de4843f47236d58517efa4 "$scratch/interface1.txt" | sha256sum -c -
printf '%s  %s\n' cbdef01b9a9962d6f536bf3ab218eb1d12bcbb9b0cdad39ba5490cdfb865aa36 "$scratch/interface2.txt" | sha256sum -c -
