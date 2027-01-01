# Benchmark protocol

How HemaWire measures speed and memory, and what may be compared with what. No HemaWire codec exists yet, so the only
measured implementation is the baseline, `std.json` parsing into `std.json.Value`. The numbers say nothing about HemaWire.

## Run it

With Blood 0.0.30 and Clang on `PATH`, from the repository root:

```sh
bench/datasets/run.sh
```

The first run fetches the pinned TOON writer. The script tests the generator, writes `bench/datasets/out/`, checks
every file against [checksums.sha256](datasets/checksums.sha256), then writes `out/record.txt` and `out/bench.json`. The two come from separate
benchmark runs, so their times differ slightly.
`out/` is not committed. This package is not a member of the root workspace, so CI does not run it.

| Command, inside `bench/datasets/` | What it does |
| --- | --- |
| `blood run --release hemawire_datasets.main -- 42` | Writes the files with another seed |
| `blood run --release hemawire_datasets.read.main` | Times disk reads only |
| `blood bench -k uniform` | Times processing only |
| `blood bench --save before`, then `blood bench --compare before` | Compares two revisions |

## Datasets

The default seed is `20270101`. The generator uses its own SplitMix64, so a Blood upgrade cannot change the data. It
writes each dataset as JSON and as TOON (comma, indentation 2), through the same pinned `toon-blood` writer as
[decision 10](../docs/decisions/accepted.md).

| Name | Rows | Content | TOON form |
| --- | --- | --- | --- |
| `small` | 1 | One order: `id`, `customer`, `total_cents` | Object |
| `uniform-N` | 10, 1000, 10000 | List of orders with the same keys | Table |
| `mixed-N` | 10, 1000, 10000 | Orders, strings, integers, other objects and lists in turn | Expanded list |
| `nested-N` | 10, 1000, 10000 | Orders with a customer object and 1 to 3 lines | Expanded list with inner tables |

About half of the identifiers are above 2^53. Strings include commas, quotes, a line break, outer spaces, text that
looks like another type, non-ASCII text and the empty string. All numbers are non-negative integers, so the sets do not
measure decimals, exponents or negative values. All files fit the default limits of the [contracts](../docs/architecture/contracts.md).

Changing the generator changes the data. Update `checksums.sha256` in the same commit, and do not compare results
across the two versions.

## Measurements

**Disk read and processing are separate.** `read.blood` times reading a whole file and nothing else, 31 times per file.
After the first read the file comes from the page cache, so this is not a cold disk figure. Benchmarks build their
input in memory before the timed loop and do no I/O. Never add the two and call it a codec's speed.

**Release only.** `blood bench` builds with `-O3`, and `run.sh` uses `--release` for the programs. `blood run` and
`blood test` default to a development build, so never record a time from them without `--release`.

| Metric | Source |
| --- | --- |
| Median and p95 time per operation | `out/bench.json` |
| Throughput | Input or output bytes divided by median time, per format |
| Allocations, heap bytes and buffer copies per operation | `out/bench.json` |
| Peak resident memory | `out/bench.json`. Includes building the input |
| Encoded size | `wc -c` on the generated files |

## Equivalent workloads

Compare two implementations only when all of these hold.

1. **Same bytes in, or same value in.** Decoders read the same file. Encoders receive the same value.
2. **Same result.** Before timing, check the output against the expected value, including every digit of every `id`.
   An implementation that reads numbers as `f64`, such as the `toon-blood` decoder, does not do the same work on these
   sets. Report it as not equivalent instead of timing it.
3. **Same level.** Dynamic to dynamic (`std.json.Value`), or typed to typed (`Vec<Order>`). `decode<T>` includes the
   model step, so it is not comparable with parsing alone.
4. **Same checks.** State the options. HemaWire rejects repeated keys, unknown fields and lone surrogates, and enforces
   limits. A parser without these checks does less.
5. **Same conditions.** One machine, one toolchain, the same `BLOOD_CPU`, overflow checks on. Alternate the two
   implementations across at least three runs, on an otherwise idle machine, and report the spread.

JSON and TOON times for the same data compare two whole paths. Report the byte sizes next to them.

Planned comparisons, once the code exists:

| Operation | HemaWire | Baseline | Sets |
| --- | --- | --- | --- |
| Parse to a value | `hemawire_json.decode_value` | `std.json.decode<std.json.Value>` | All |
| Write from a value | `hemawire_json.encode_value` | `std.json.encode` | All |
| Typed JSON, both ways | `hemawire_json.decode<T>`, `encode` | `@derive(std.Json)` with the same struct | `small`, `uniform`, `nested` |
| TOON writing | `hemawire_toon.encode_value` | `toon.encode` with numbers as raw text | All |
| TOON reading | `hemawire_toon.decode_value` | None equivalent today | All |

## What a record must contain

`env.sh` prints the hardware, kernel, Blood and Clang versions, commit and CPU target. Add the seed, the command, the
metrics above and the controls: other load, number of runs, and whether the machine is virtual or throttles its clock.
Keep `record.txt` and `bench.json` together. A result without them is not evidence.

Shared virtual machines and CI runners are noisy. Use them to check that the harness runs, not to publish speed claims.
