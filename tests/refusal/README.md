# Allocation refusal client

Run each case in a fresh disposable copy of the package. Replace the list test
client with `tests/refusal/src/Main.ob`, then use `tests/plant.sh` to inject a
single refusal into that copy's `src/Jinn/Rt.ob` before the existing Bosun
`listcheck` gate. Do not run this client without an injection: it expects one
refusal. The first replacement adds a module-local, initially FALSE flag:

```sh
sh tests/plant.sh src/Jinn/Rt.ob 'EXTERN "C" PROCEDURE cText(s: C.Pointer; VAR out: STRING)' 'VAR refuseOnce: BOOLEAN; EXTERN "C" PROCEDURE cText(s: C.Pointer; VAR out: STRING)'
```

Choose exactly one of these replacements in each fresh copy:

```sh
sh tests/plant.sh src/Jinn/Rt.ob 'NEW(v.small)' 'IF ~refuseOnce THEN refuseOnce := TRUE ELSE NEW(v.small) END'
sh tests/plant.sh src/Jinn/Rt.ob 'NEW(v.dir)' 'IF ~refuseOnce THEN refuseOnce := TRUE ELSE NEW(v.dir) END'
sh tests/plant.sh src/Jinn/Rt.ob 'NEW(v.dir.b[k])' 'IF ~refuseOnce THEN refuseOnce := TRUE ELSE NEW(v.dir.b[k]) END'
```

The client checks refusal, unchanged length and first item, successful retry,
and frees each item and the list. Use the existing allocator diagnostics in
listcheck to check heap cleanup. The directory and block cases cross the first
64-position boundary; the small-block case refuses the first insertion.

For row admission, substitute `tests/refusal/src/Rows.ob` as the list client.
In each fresh copy add the same module-local flag as above, then choose one of
these injections. The count guard permits the initial one-key commit and
refuses the subsequent 65-key admission:

```sh
sh tests/plant.sh src/Jinn/Rt.ob 'NEW(v.small)' 'IF ~refuseOnce & (n > 64) THEN refuseOnce := TRUE ELSE NEW(v.small) END'
sh tests/plant.sh src/Jinn/Rt.ob 'NEW(v.dir)' 'IF ~refuseOnce & (n > 64) THEN refuseOnce := TRUE ELSE NEW(v.dir) END'
sh tests/plant.sh src/Jinn/Rt.ob 'NEW(v.dir.b[k])' 'IF ~refuseOnce & (n > 64) THEN refuseOnce := TRUE ELSE NEW(v.dir.b[k]) END'
```

The client verifies the existing native key after refusal, retries, and
finishes all 65 slots. The plant script uses awk `index` and string
concatenation rather than substitution, so ampersands are literal.
