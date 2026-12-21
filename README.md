# Jinn runtime for Oberon

`Jinn.Rt` is the Oberon runtime support module for Jinn-generated code. This package contains the runtime source only: it does not contain the Jinn SDK, generated pages, handlers, fonts or fixtures. The runtime is MIT licensed; the separately obtained SDK has its own terms. The owner authorized the MIT release of `Jinn.Rt`. Its original SDK 0.2.19 source had SHA-256 `aff67823448165354bd1dd4a2575a7940064018150e050e533d38a3431e0d16b`.

## Getting started

Install Oberon and obtain a compatible Jinn SDK separately. Once the package is available from your configured registry, add it to an Oberon project:

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/jinn '=1.0.1'
```

For a locally staged registry, configure its hub and CA as directed by the registry operator. The commands above do not establish that a public release exists. To check the interface marker, put this in `src/Main.ob`:

```oberon
(* SPDX-FileCopyrightText: Copyright (C) Alexander R. Croft *)
(* SPDX-License-Identifier: MIT *)
MODULE Main;
IMPORT Rt := Jinn.Rt;
CONST interface = Rt.Interface3;
PROCEDURE main(): INTEGER;
BEGIN ASSERT(interface & Rt.Interface1 & Rt.Interface2) RETURN 0 END main;
END Main.
```

Run `oberon check .`. Real generated applications also need generated modules, host handlers, the native SDK and a link against its `libjinn`; this marker-only check does not test native linking or behavior.

## Compatibility

This package is version 1.0.1 and carries Interface3 source SHA-256 `8b0fcc099f324a65fab57fa2b2a1b158eb6cb21924cb4496a6fe56ca3e943e8a`. Interface1 and Interface2 remain exported, with their earlier declarations retained. The generated Oberon from Jinn SDK 1.0.0 targets `Rt.Interface3`; alpha.3-generated code targets `Rt.Interface1`. Interface3 is required for the former. A marker or normalized declaration digest only checks the declared interface, not native ABI or runtime behavior.

The native integration target is Jinn SDK 1.0.0 on Linux x86-64, with renderer C ABI 44 and runtime ABI 3. Obtain and link the separately licensed SDK. Its native ABI and the Oberon interface markers are distinct contracts. The existing SDK pin and ABI probes identify the external SDK used by these checks; run them with the actual SDK before relying on compatibility.

Generated code targeting Interface3 has result-bearing construction and mutation procedures. Hosts must check `S.Init`, `Replace{R}` and the results of `Assign{R}`, `{R}ListAssign`, `{R}ListCopy`, list/record setters, and `S.Emit<N>`; handler signatures and `Dispatch` / `DispatchEvent` signatures remain unchanged. Consult the generated module for exact signatures. `Rt.AssignSame` means no change, `Rt.AssignChanged` means an assignment committed, and `Rt.AssignFailed` means it failed. A dispatch root's fault can be inspected with `S.Fault`: a latched root refuses subsequent dispatch until the host calls `S.ClearFault`, after which it may retry. `DispatchIn` routes without latching and `PushEmit` is exported.

## Event views

The typed event `*Of` procedures return TRUE only when the event has the requested type. On FALSE they clear every public and private field of the corresponding view; `InputChecked` then returns FALSE, `SubmitValue` returns FALSE with an empty output string, and `SelectionValue` returns FALSE with an empty output string. After a successful `InputOf`, `InputChecked` uses a native value borrowed from the event; `Input.value` itself is copied into an Oberon string. After a successful `SubmitOf`, `SubmitValue` uses borrowed controls, and after a successful `SelectionOf`, `SelectionValue` uses borrowed selection values. Keep the originating event alive and unchanged while calling these three accessors, and do not call them on those successful views after the event is freed. The other typed views expose copied scalar and string values.

## Failure and ownership limits

Use `TryListInit`, `TryRowsInit`, `TryIdsInit`, `TryFlushInit`, and `TryScratchInit` on known empty owners. They refuse a live owner without replacing it. `TryEventParse` returns `StatusInvalidArgument` for a live event, `OutOfMemory` for an acquisition refusal, or the parser status; an ordinary malformed input does not by itself latch an allocation fault. Legacy initializers and `EventParse` retain their assertion-based behavior. The `Try` operations do not cover every implicit managed allocation trap or native abort.

`ListReserveStatus` distinguishes invalid arguments or a request beyond the 262144-position list limit from allocation refusal (`OutOfMemory`). `ListReserve` is a Boolean convenience. Reservation can retain capacity on failure; stage fallible work on disposable owners, not committed state. Reservation covers list storage under exclusive ownership, not separate boxes or strings. The list uses 64-position chunks and a 4096-block directory; change masks use one 64-bit `SET`. Empty-owner cleanup is supported; free item contents and list items before releasing their containers.

The current generated-code recovery contract has known gaps:

- A later handler argument allocation, or an argument reading a field written by a bind in the same node, cannot undo an earlier handler in that dispatch. A parent emit failure after a child commits cannot roll back the child.
- A refusal during flush is reported as `Rt.CxOom` but flush changes are not undone. Non-allocation parse failures do not latch a fault.
- The generator rejects nested records containing lists as handler arguments. Inspecting internal `libjinn` allocation counts requires native instrumentation.
- Generated C does not yet provide the same refusal contract. Allocation failure behavior differs.

These are documented limitations, not a promise of transactionality for arbitrary generated applications.

To build a generated application using the separately linked shared library, set `SDK` to the absolute `package/sdk` directory containing `lib/libjinn.so`, then use the same link and runtime search arrangement as the checks:

```sh
oberon build . --heap arena --object "$SDK/lib/libjinn.so" --crt -lm -lc -o app
LD_LIBRARY_PATH="$SDK/lib" ./app
```

Your generated application's arguments and resource setup depend on the page and host.

## Running the tests

The existing Bosun checks use an explicitly supplied compiler, SDK and fresh scratch directories. Set `COMPILER` to the absolute compiler path and `SDK` to the absolute `package/sdk` directory, containing `lib` and `include`. They fetch no SDK. The marker checks are separate from native compatibility checks:

```sh
bosun check
bosun test compiler="$COMPILER" scratch="$SCRATCH" suite=interface
bosun test compiler="$COMPILER" scratch="$SCRATCH" suite=missing
bosun abi sdk="$SDK" scratch="$SCRATCH" kind=renderer
bosun abi sdk="$SDK" scratch="$SCRATCH" kind=runtime
bosun symbols sdk="$SDK" scratch="$SCRATCH"
bosun digest upstream="$GENERATOR_TEST" scratch="$SCRATCH"
bosun listcheck compiler="$COMPILER" sdk="$SDK" scratch="$SCRATCH" profile=debug allocator=arena
```

Run each invocation with a fresh empty scratch directory. `GENERATOR_TEST` is the matching external `jinn-build` test source `tests/oberon_backend.rs`; its normalizer is built in scratch. The digest check verifies Interface3 and the two earlier declaration sets separately. `listcheck` accepts `profile=optimized` and `allocator=native`. The `generated` and `replay` Bosun tasks require separately supplied generated projects, installed runtime, SDK, fonts and expected output. They neither include nor distribute those inputs. See the repository's existing check definitions for parameters.

## Learn more

See [oberonlang.org](https://oberonlang.org).

## Licence

[MIT](LICENSE). Copyright Alexander R. Croft. Published by Frogfish LLC. The separate SDK is subject to its own licence.
