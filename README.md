# @oberon/jinn

`Jinn.Rt` is the Oberon support runtime for Jinn-generated applications. This
package contains the Interface1 runtime; applications still need their generated
modules, their handlers, and a separately obtained compatible Jinn SDK. It does
not distribute the SDK, generated applications, fonts, or Jinn fixtures.

The owner approved the MIT release of `Jinn.Rt` for this package. Its source is
imported byte for byte from the 0.2.19 SDK source tree; SHA-256:
`aff67823448165354bd1dd4a2575a7940064018150e050e533d38a3431e0d16b`.
The runtime exports `Interface1`; generated code references this constant to
reject an absent interface. The generated header's declaration digest is not
an independent check of the native SDK ABI or of behavior.

## Compatibility and limits

The tested candidate is the external Linux x86-64 SDK identified by
`tests/sdk-pin.sh`; compatibility is subject to the separately run checks below.
Its package metadata says `1.0.0-alpha.3`, whereas its native header says
`1.0.0-preview.1`; the ABI probe checks the library's reported version and
build ID against that header. Renderer C ABI 44 and runtime ABI 3 are separate
contracts from Oberon `Interface1`. Neither an interface marker nor a successful
compile establishes native compatibility. Consult the SDK's own license before
using it.

Interface1 is the existing prototype, not a scalable replacement: lists use
64-entry chunks and a fixed 4096-block directory (262144 positions), and change
masks are a single Oberon SET of 64 bits. Allocations can fail by trapping. A
scalable multiword-mask and capacity contract needs coordinated generator and
runtime changes; it is not claimed by this package.

## Qualification

Run each command in its own approved gate. Supply absolute paths and a fresh,
existing empty scratch directory. No fixture or SDK is fetched by these tasks.

```sh
bosun check
bosun test compiler="$COMPILER" scratch="$SCRATCH" suite=interface
bosun test compiler="$COMPILER" scratch="$SCRATCH" suite=missing
bosun abi sdk="$SDK" scratch="$SCRATCH" kind=renderer
bosun abi sdk="$SDK" scratch="$SCRATCH" kind=runtime
bosun symbols sdk="$SDK" scratch="$SCRATCH"
bosun digest upstream="$GENERATOR_TEST" scratch="$SCRATCH"
bosun listcheck compiler="$COMPILER" sdk="$SDK" scratch="$SCRATCH" profile=debug allocator=native
bosun generated compiler="$COMPILER" scratch="$SCRATCH" page="$PAGE" installed="$INSTALLED"
bosun replay compiler="$COMPILER" scratch="$SCRATCH" sdk="$SDK" page="$PAGE" fonts="$FONTS" expected="$REFERENCE" profile=debug installed="$INSTALLED" allocator=native
```

Create the cold-installed consumer first, using one shared staging scratch for
both commands (each invocation in its own gate):

```sh
node ../oberon-ecosystem/stage-fixture.mjs install "$STAGE" "$COMPILER"
node ../oberon-ecosystem/stage-fixture.mjs restore "$STAGE" "$COMPILER"
INSTALLED="$STAGE/staging/cold-client"
```

`GENERATOR_TEST` is the external generator source test `tests/oberon_backend.rs`; its normalizer is compiled only in scratch, not shipped in this package.

`listcheck` and `replay` also accept `profile=optimized` and
`allocator=arena`. Generated checks copy an
external project into scratch, reject a second runtime provider, and record
input digests. Replay is intended for the external `todo` and
`lesson-05-keyed-lists` baseline drivers and their reference patch logs; it
requires explicit page and ID cleanup, checks compiler heap records, and
compares the whole output byte for byte. The caller supplies the documented
baseline fonts and reference artifacts. These tests neither redistribute nor
publish those inputs.
