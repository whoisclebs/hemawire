# HemaWire next to `std.Json`, Sera and `toon-blood` (J5)

How long the same work on the same bytes takes, what it allocates and what it costs to build
([#45](https://github.com/whoisclebs/hemawire/issues/45), following [the protocol](../protocol.md)).

**In short.** On the two largest sets, reading JSON into structs with HemaWire takes 1.1 to 1.3 times as long as with
`std.Json` and 2.3 to 2.6 times less than with Sera. Writing structs as JSON is faster than both: 1.6 to 1.8 times
against `std.Json` and 3.6 to 4.4 times against Sera. Untyped `std.json.Value` and TOON work is still slower than
`std.Json` and `toon-blood`. These figures describe one shared virtual machine and synthetic data. They are not a
general speed claim.

## Run it

Blood 0.0.30, Clang, Python 3, Git and network access, from anywhere in the repository:

```sh
bench/report/run.sh            # records to bench/report/out/, which is not committed
bench/report/run.sh DIR        # records to DIR, e.g. to keep results/ as it is
```

`RUNS` (5), `SAMPLES` (15) and `BUILDS` (3) set the repetitions. The script copies the packages into a temporary
workspace, writes the [X1 datasets](../protocol.md#datasets) and checks their checksums, runs
[verify.blood](verify.blood), then the benchmarks and the builds.

## Record

[results/](results/) holds one run of the script: [env.txt](results/env.txt), [verify.tsv](results/verify.tsv), five
`bench-*.json`, [compile.tsv](results/compile.tsv), the lock file used, and [tables.md](results/tables.md) with every
set and measure.

- Code: `main` at `0074bf9`, which has the optimization of
  [#112](https://github.com/whoisclebs/hemawire/issues/112). The only change on top is the title of one table in
  `summarize.py`.
- Machine: KVM virtual machine, Intel Xeon at 2.10 GHz, 4 threads, 15 GiB, Linux 6.18. Other load was not
  controlled; the load average went from 0.70 to 1.54 during the run.
- Toolchain: Blood 0.0.30, Clang 18.1.3, release builds, default `BLOOD_CPU`, overflow checks on.
- Five runs of 15 samples. Each figure below is the median of the five run medians. `tables.md` has the lowest and
  highest of them, and p95. Runs alternate the libraries, since each case runs them one after the other.

## What is compared

Before any timing, [verify.blood](verify.blood) checks on every set that the implementations paired below give the
same value or the same bytes, digit for digit, and that the inputs equal the X1 files.

| Comparison | Implementations | Differences in what they check |
| --- | --- | --- |
| JSON text and `std.json.Value` | `hemawire_json`, `std.json` | HemaWire refuses lone surrogates, which takes a second pass, and enforces limits when reading and writing |
| JSON text and structs | `hemawire_json`, [Sera](https://github.com/m-srk/sera/tree/d119c978bf722bf4be2978e61433478303295a83), `@derive(std.Json)` | HemaWire and Sera refuse repeated keys and unknown members (Sera with `deny_unknown_fields`). `std.Json` ignores unknown members. Sera's limits and handling of lone surrogates were not checked |
| `std.json.Value` to TOON | `hemawire_toon`, `toon-blood` with numbers as raw text | HemaWire checks the tree first. `toon-blood` needs the tree copied into its own type, which is timed |

Sera `d119c97` declares Blood 0.0.27 and builds unchanged on 0.0.30 as a dependency.

**Left out, and why.**

- **Reading TOON** is timed for HemaWire alone. The `toon-blood` reader turns numbers into `f64` and gives different
  values on every set but `small` ([verify.tsv](results/verify.tsv)), so it does not do the same work.
- **The TypeScript reference** (`@toon-format/toon`) does not build with Blood and runs on another runtime. It was not
  timed.
- **Sera's other formats** are not TOON or JSON, and `std.Json` has no TOON.
- **`toon-blood` writing its own tree** is listed in `tables.md` as a lower bound. It is less work, not a pair.

## Results

Largest sets: `uniform_10000` (10,000 flat orders, 610 kB of JSON) and `nested_10000` (10,000 orders with a customer
and 1 to 3 lines, 1.65 MB).

| Operation | Set | HemaWire | Sera | `std.Json` or `toon-blood` |
| --- | --- | ---: | ---: | ---: |
| JSON to structs | `uniform_10000` | 0.69 ms | 1.59 ms | 0.55 ms |
| JSON to structs | `nested_10000` | 2.94 ms | 7.65 ms | 2.60 ms |
| Structs to JSON | `uniform_10000` | 0.46 ms | 1.69 ms | 0.75 ms |
| Structs to JSON | `nested_10000` | 1.48 ms | 6.49 ms | 2.65 ms |
| JSON to `Value` | `uniform_10000` | 2.17 ms | | 2.03 ms |
| JSON to `Value` | `nested_10000` | 12.0 ms | | 10.5 ms |
| `Value` to JSON | `uniform_10000` | 1.44 ms | | 0.93 ms |
| `Value` to JSON | `nested_10000` | 5.20 ms | | 3.61 ms |
| `Value` to TOON | `uniform_10000` | 12.1 ms | | 9.28 ms |
| `Value` to TOON | `nested_10000` | 75.2 ms | | 66.3 ms |
| TOON to `Value` | `nested_10000` | 61.2 ms | | not equivalent |
| TOON to structs | `nested_10000` | 68.5 ms | | not equivalent |
| Structs to TOON | `nested_10000` | 94.7 ms | | not equivalent |

On `small`, one struct of 63 bytes, decode takes 58 ns against 34 ns for `std.Json` and 203 ns for Sera, and encode
takes 41 ns against 42 ns and 161 ns.

Memory for typed JSON on `nested_10000`:

| | HemaWire | Sera | `std.Json` |
| --- | ---: | ---: | ---: |
| Heap per decode | 4.1 MB | 25 MB | 4.1 MB |
| Allocations per decode | 10,014 | 10,037 | 10,013 |
| Heap per encode | 4.2 MB | 21 MB | 1.6 MB |
| Allocations per encode | 16 | 20 | 1 |
| Peak process memory, decode | 20 MB | 27 MB | 20 MB |

## Before and after #112

The same harness, on the same kind of machine, before the optimization (code at `1a08fbd`, in the history of this
folder at commit `235b865`) and after it. `std.Json` and Sera did not change, and their figures moved by 13% or less
in this table, which shows how much of the difference is noise.

| `nested_10000` | Before | After |
| --- | ---: | ---: |
| HemaWire, JSON to structs | 60.9 ms | 2.94 ms |
| HemaWire, structs to JSON | 36.3 ms | 1.48 ms |
| `std.Json`, JSON to structs | 2.41 ms | 2.60 ms |
| `std.Json`, structs to JSON | 2.59 ms | 2.65 ms |
| Sera, JSON to structs | 7.28 ms | 7.65 ms |
| Sera, structs to JSON | 5.74 ms | 6.49 ms |

## How a typed call gets there

Derived models and the library's own go straight between the text and the value. When that direct path meets an error,
or anything it is not sure about, the adapter repeats the work through `std.json.Value`, which decides and builds the
error. A hand-written model still goes through a tree for its own value. `tables.md` times the steps of the tree path
alone. An input that ends in an error is therefore read more than once, and that case was not timed.

**Size.** TOON is half the size of JSON for the flat tables, about the same for the nested sets (0.94 to 1.05) and
about 1.2 times larger for the mixed lists.

**Build.** A release build of one struct read and written once, from an empty compiler store with the packages already
fetched:

| Program | Time | Binary |
| --- | ---: | ---: |
| Prints a line | 0.28 s | 97 kB |
| `@derive(std.Json)` | 0.45 s | 180 kB |
| `hemawire_json` | 0.93 s | 403 kB |
| `hemawire_toon` | 0.99 s | 334 kB |
| `sera_json` | 0.83 s | 346 kB |

With the store filled and nothing changed, each takes 0.02 s or less.

The table uses one small struct. Derived structs with many fields build more slowly since #112: one of 160 `u64`
fields took 7.0 s in a cold release build against 2.7 s before. The deriver's step budget is also reached sooner: a
struct of 175 `u64` fields compiles and one of 180 does not, where before 210 compiled and 220 did not.

## Limits of these figures

- **One noisy machine.** The highest of five run medians can be 1.5 to 2 times the lowest. The absolute times will
  differ on another machine.
- **Synthetic data.** Short strings and non-negative integers. No decimals, no large strings, nothing near the limits.
- **Size.** Nothing above 1.65 MB of JSON. [The reader measurements](../decode/README.md) cover hostile shapes.
- **Memory.** Heap and allocations are per operation. Peak process memory includes the runtime and building the input,
  so it is no measure of one call.
- **Not available.** Hardware counters (`blood bench --hw` printed none here), CPU frequency control, energy, peak
  memory of one operation alone. Not measured: Wasm, cold disk reads, reads that end in an error, options other than
  the defaults.
