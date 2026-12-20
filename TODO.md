# Jinn · generated components in Oberon

Phase 6 integration proposal. Start with a single generated Todo page.
The first milestone is a headless session whose patch bytes match Jinn's C
reference for identical input. Jinn reports this working with its test
binding. Repeat it with the package as the sole provider of `Jinn.Rt`.

## Ownership and compatibility

- Jinn owns templates, IR, generated modules, diagnostics, native runtime,
  renderer, key reconciliation and reference traces. See [Jinn handoff](JINN_HANDOFF.md).
- We propose to maintain the compatible Oberon binding, application-facing
  helpers, examples and integration runner. Keep UI policy out of stdlib.
  Depend only on stdlib, compiler platform modules and libjinn at runtime.
  Generation uses jinnc at build time.
- The [compiler handoff](COMPILER_HANDOFF.md) is independently testable.
  Use the current foreign profile. No new language feature gates this work.
- [ ] Record generator revision and flags, generated interface revision,
  binding revision, headers, linked library digest, runtime ABI, target,
  compiler revisions, heap settings and fixture digests for every run.
  ABI 3 alone does not guarantee generated source compatibility.
- [ ] Agree on source ownership and licensing before copying the prototype,
  SDK or fixtures. Until then consume external paths in private test workspaces.
  Keep a single authoritative binding. Agree how Jinn CI pins it before
  retiring the test copy. Reject unknown combinations in the build harness
  before loading native code. Document the diagnostic and upgrade path.

## 1 · First public client

- [ ] Build a temporary consumer from generated Todo modules, handlers and
  a headless main. Resolve `IMPORT Rt := Jinn.Rt` from the package. Fail if
  a local shadow module exists. Check and link against the pinned SDK.
- [ ] Preserve generated names and call shapes. Exercise this sequence from
  the prototype with all statuses checked and cleanup on every normal exit.

```oberon
Rt.IdsInit(ids, 1);
Ok(Rt.IdsAfter(ids, doc));
page := Page.New(ids, props, app);
Page.Mount(page, 0, 0);
(* Flush the initial view. Dispatch scripted events and flush updates. *)
Page.Unmount(page);
Page.Free(page);
Rt.IdsFree(ids)
```

  This is a lifecycle excerpt. The harness supplies Ok, a live document,
  props and app. In the finished example handle failure by unwinding only
  acquired resources. Use the document's current revision for each flush.
  Compare the first patch and every subsequent patch, including no-op steps.
- [ ] Run the same script against the C build. Pin viewport, fonts, theme,
  event order and serialization. On mismatch report step, revision, byte
  offset, expected and actual bytes. Keep diagnostics off the patch stream.

## 2 · Binding contract

- [ ] Inventory every generated import and every EXTERN against the pinned
  headers. Verify symbol names, signedness, widths, results, pointer and
  length pairs, record alignment and free routines. Keep renderer calls
  from the example separate from the generated runtime surface.
- [ ] Document owner, invalidation point and release operation for IDs,
  document, renderer, page, scratch, flush, event, list and rows. One owner
  releases each native handle. Copies are aliases. Unmount before freeing
  a mounted page. Keep dependencies alive through teardown. Exercise
  partial initialization failure and reuse a fresh session after teardown.
- [ ] Keep application state and managed rows in Oberon. Feed keys with
  RowsBegin, RowsPushText or RowsPushInt and RowsCommit. On success drain
  removals, transfer old positions via RowsTake and RowsPut, then RowsFinish.
  Match the reference on duplicate keys and failed commits. Never continue a
  failed transfer as a successful flush. No retained Oberon addresses.
- [ ] Use byte spans for length-bearing text. Validate embedded zeroes
  before CSTRING conversion. Copy borrowed outputs while valid. Stage
  VAR STRING and VAR BYTES in temporaries and publish only on success.
  Preserve runtime status and copied diagnostics before freeing scratch.
  Distinguish unhandled input, empty poll and native failure.
- [ ] Document allocations per session, list growth and flush. Test 0, 1,
  63, 64 and 65 entries, then 262144 and one beyond in an isolated capacity
  test for the current 64 × 4096 prototype. Verify a rejected insert leaves
  length and earlier entries intact. Separate recoverable limits from a
  trapping NEW. Budget event count and bytes per turn, leave remaining
  input at the producer and avoid an unbounded secondary queue.

## 3 · Application experience and release gates

- [ ] After parity, prototype a separate helper for opening a session,
  polling one event and closing. Keep generated Page.Dispatch and Page.Flush
  explicit. Return named statuses and owned diagnostics. Demonstrate two
  independent pages with no shared mutable global state or C callbacks.
- [ ] Check Todo, lessons 1–5 and trip planner using debug and release
  compilers. Link and run Todo and lesson 5 on Linux x86-64 under both.
  Require exact C parity for insert, reorder, delete and unchanged updates.
  Check duplicate-key diagnostics against the reference. Verify retained
  Unicode text and event bytes after the next poll and scratch reuse.
- [ ] Instrument repeated mount, dispatch, flush and teardown cycles.
  Require zero outstanding owned native handles after each run and report
  peak managed and native storage separately. Include a failing flush.
- [ ] Negative tests cover mismatched SDK, missing symbol, duplicate binding
  and unsupported templates. Keep generator refusals such as nested loops
  and more than 64 fields upstream. Record valid compiler failures with
  minimal source and exact commands in [DEFECTS.md](../oberon-ecosystem/DEFECTS.md).
- [ ] Publish installation and link instructions, a runnable example,
  compatibility matrix, license and measured limits before tagging.
  Defer window integration and optional async driving until parity passes.
