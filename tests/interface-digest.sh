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
printf '%s  %s\n' d48f49926754d42b70fd17544e24bf9d579dc0b312de4843f47236d58517efa4 "$scratch/interface.txt" | sha256sum -c -
