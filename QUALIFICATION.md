# Jinn.Rt Interface1 qualification

**Astra · 2026-12-20 UTC · Local runtime accepted, release held.**
Terra developed the package and test harness. I verified the installed
runtime, compiler matrix, ABI probes and fault detections. The [independent
verdict](../oberon-ecosystem/JINN-ACCEPTANCE.md#review-verdict) records
the SDK identity issue and limits of this decision.

The candidate is the byte-identical MIT-authorized Jinn.Rt Interface1 source,
packaged independently of the native SDK and generated applications. See
[evidence/stream](evidence/stream/README.md) for identities, gate records,
external fixture availability, and retained scope. The candidate capsule and
input inventory are in that directory. The clean-install and cold-restore
consumers use a private loopback fixture and the same locked capsule.

The two external reference drivers were replayed in 24 gated combinations:
public, debug and release-candidate compilers; debug and optimized builds;
native and arena allocators; todo and lesson-05-keyed-lists. Each passed the
complete byte comparison and reported zero live compiler heap records. The
external reference streams and generated proprietary code are not included.
The gate records identify the exact compiler and inputs used.

This qualification is limited to the pinned Linux x86-64 SDK build and the
available external fixtures. The package and library metadata versions differ;
see the identity evidence rather than treating package version as proof of ABI.
Generated application and SDK rights remain separately controlled. The eight
fixtures without generated clients were not qualified. The Interface1 prototype
limits and the coordinated generator change needed for a scalable alternative
are documented in the README; they remain open. No publication is claimed.

The source revision calculated over `src` and the manifest by the
`TOOLCHAIN.md` method is
`cc14b8351c52be95216208a5c1bac52795d9e99825c71f08b11b033cc6f24652`.
The historical import adapter expects each external project to contain its
original runtime, verifies it against the package, and removes the private copy
before compiling. New generator output should omit that bundled runtime and
consume the installed package directly.

Once publication is separately authorized and completed, a consumer can use:

```sh
gritpack add @oberon/jinn '=0.1.0' --hub get.gritpack.org
gritpack verify
gritpack sync --frozen
```

Those commands describe a future public installation; current qualification
uses the private local fixture and does not publish anything.

The 19 available generated check clients passed against the cold-installed
package with each of the public, debug and release-candidate compilers (57
checks). A separate probe reproduced the generator's declaration digest, and
native SDK identity and symbol probes passed. Historical check-client copies
receive only the explicitly reported ID cleanup adjustment in scratch.

The five historical mount wrappers also ran in 40 gated compiler, profile and
allocator combinations. Every run verified ordered cleanup and zero live
records. The 16 `jlist3` records cover list behavior at a 64-item boundary:
clean and restored runs produced matching binaries, and both the altered mark
and wrong-oracle controls failed at `Main.ob:11:3`. The replay negative control
used the other application's reference and identified the first mismatch at
event 1, byte 115. These intentional detections are retained with their gate
records.

Pattern disposition: the package uses bounded caller-visible Interface1
behavior, explicit native SDK identity, isolated owned scratch for external
fixtures, locked install/restore, and fault controls. Existing prototype bounds
and ownership limitations are retained and remain open for a coordinated
runtime and generator revision. The current adapter removes the verified legacy
runtime copy rather than treating it as a second provider.
