# Property tests across formats (Q4)

```sh
qa/properties/run.sh              # 500 seeded tapes per property
SEEDS=3000 qa/properties/run.sh   # the recorded run, about 17 minutes
```

The script copies `core`, `json`, `toon` and this folder into a throwaway workspace. It is not part of `ci/check.sh`
or of a workflow.

## What is checked

The agreed equivalence of a dynamic value: JSON keeps the tree as written. TOON keeps every member and item in order,
every string, and every digit, with numbers in the canonical form of TOON 4.4 section 2 (`1.50` reads back as `1.5`,
`-0` as `0`).

| Suite | Legs |
| --- | --- |
| Dynamic values | JSON and TOON round trips, stable text, JSON to TOON to JSON, TOON to JSON to TOON |
| Typed models | typed round trips, stable text, typed on one side and dynamic on the other, model to model across formats |
| Omitted keys | a document without `note`, `tag`, `count` and `label`, and with the alias `name`, reads as the declared defaults in both formats |

A typed model is compared by a projection of its observable fields (`tree_view` in `models.blood`), which does not go
through `hemawire.Model`. The skipped field is left out, and `f64` is compared as a value (`-0.0` equals `0.0`).

## Tested domain

- **Dynamic:** up to 4 levels of containers below the root, plus the row and group objects inside them. Objects of up
  to 4 members, lists of up to 5 items, uniform rows (tables, keyed tables, field groups). Keys and strings of up to 4
  fragments from a pool with delimiters, headers, quotes, backslashes, control characters, non-ASCII text and scalar
  look-alikes. Numbers up to 41 digits, fractions, exponents up to 39 and the spellings of negative zero.
- **Typed:** `u64`, `i64`, any finite `f64` by its bits, `bool`, `str`, `Option`, `Vec`, nested `Vec`, `std.Map`,
  nested structs, enums without data (with `rename` and `alias`), and the attributes `rename`, `alias`, `omit_none`, `skip` and declared defaults.
- **Layouts:** indent 1 to 4, comma, tab and pipe, strict and permissive.

Not covered: documents near the limits, deeper nesting, large collections, invalid input,
`UnknownFields.Ignore` and targets other than x86_64 Linux.

## Recorded run

Blood 0.0.30, x86_64 Linux, library as of `065fcab`. **No failure was found in the library.**

| Run | Engine | Inputs | Result |
| --- | --- | --- | --- |
| Seeded tapes, 3 properties | VM | seeds 0 to 2999 each | pass |
| Dynamic census | VM and native | 20000 seeds, 13744 distinct values | pass |
| Typed census, round trips and omissions | VM and native | 5000 seeds, 5000 distinct models | pass |
| Reduced replay | VM and native | 1 | pass |

Distinct inputs are counted by the census, not over the seeded tapes. In the dynamic census, TOON documents with each
form: table 5913, keyed table 518, field group 2332, list item 2804, inline list 4375, empty document 1100. Layouts:
comma 6663, tab 6618, pipe 6719, strict 15018, permissive 4982, indent 1 2523, indent 4 5891.

Seeded tapes (`seed: u64, mut t: std.Tape`) run only on the VM in Blood 0.0.30. The native engine therefore repeats
the census, which builds its inputs with `std.tape.fresh(seed)`.

## Reproducing a failure

A failing property prints the seed, a `bt1_` token for the reduced input, and the input itself.

```sh
# inside the throwaway workspace that run.sh leaves behind
blood test --replay '<token>' --engine vm
blood test properties -k "<test name>" --seed <seed>
```

A census failure prints its seed: build the case with `std.tape.fresh(<seed>)` as the census loop does.
