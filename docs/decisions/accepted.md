# Accepted decisions for 0.1.0 (A1)

Status: **accepted** ([#9](https://github.com/whoisclebs/hemawire/issues/9)). This file settles the open points of the
phase 0 notes in this folder. Where they differ, this file wins. Signatures are in
[the module contracts](../architecture/contracts.md), file ownership in [the ownership map](../architecture/ownership.md).

Nothing here is implemented by this change. Each item names what was checked and what is still a target.

## Decisions

| # | Topic | Decision |
| --- | --- | --- |
| 1 | Shared value | `std.json.Value`, unwrapped. Numbers stay as `std.json.Number.text` until the model converts them |
| 2 | Model | `hemawire.Model` keeps its two static functions. Typed entry points are free functions bounded by `<T: hemawire.Model>` |
| 3 | Derive | `@deriver` on the trait in `core`. Manual impls stay public |
| 4 | Errors | One `hemawire.Error` for every failure of a public function. Add `ErrorKind.Unknown` and `ErrorKind.Limit` |
| 5 | Unknown fields | **Rejected by default.** `UnknownFields.Ignore` is an option of each decode call, carried by `Context` |
| 6 | Positions | The adapter fills the position into the error after the model fails. The TOON reader keeps a table from path to position, and JSON walks the input again |
| 7 | JSON | `std.json` reader and writer. Check the tree before writing |
| 8 | Lone surrogates | Rejected by the JSON adapter |
| 9 | TOON reader | Our own |
| 10 | TOON writer | Reuse [`toon-blood` 0.1.0](https://github.com/davidbasilefilho/toon-blood/tree/eb945b8690ad6e22d0ce70709af8184fc415ddce) (Apache-2.0), pinned, hidden behind our API |
| 11 | `-0` | The TOON reader turns a negative zero into `0`, as TOON 4.4 requires. JSON `-0` for `u64` stays `Range` |
| 12 | Maps | An ordered map with text keys is `std.Map<str, V>` |
| 13 | Dependencies between our packages | By name, with no `source`. See the blocker below |

### Why

- **Unknown fields (5).** A misspelled optional field would otherwise be dropped without a word. This differs from
  `@derive(std.Json)`, which ignores them, so the README has to say it.
- **Positions (6).** `hemawire.required` drops coordinates by design, and threading them through `Model` would change
  the trait. The error already carries the path, so the adapter can look the position up afterwards. Manual and
  derived models need nothing extra.
- **Surrogates (8).** `std.json.Value` replaces `\ud800` with U+FFFD. A library that promises exact data should not
  change a string silently. The cost is a first pass with `std.json.Doc.parse_bytes_with` and `surrogates: .Reject`.
  The cost was not measured.
- **Writer (10).** With numbers handed over as text, the reused writer passed the 160 TOON 4.4 encode cases in
  [E0](toon-encode.md). Writing our own would repeat about 440 lines of layout and quoting. The upstream decoder
  converts to `f64`, so it is not used.

## Blocker found and resolved: path dependencies do not install

`json` and `toon` depend on `core` with `source: .Path`. A package fetched from Git cannot do that, so neither adapter
can be installed by a consumer today. Reproduce with Blood 0.0.30, from a directory outside the repository whose
`package.blood` depends on `hemawire_json` through `.Git { url, rev, path: "json" }`:

```text
$ blood pkg lock
pkg: ...: external package dependencies must use locked names, not paths: hemawire in hemawire_json (...)
```

(The message above was observed with the `toon` package. The rule is the same for `json`.)

**Fix:** the adapter declares `Dep { name: "hemawire" }` with no source, and the consumer declares both `hemawire` and
the adapter with `.Git` from the same revision. Checked with a temporary copy of the workspace served from `file://`
(`BLOOD_PKG_ALLOW_LOCAL=1`): `blood check` and the tests pass inside the workspace, and `blood pkg lock` plus
`blood test` pass outside it, with `toon-blood` resolved as a transitive dependency and no `Grant`.
Owners: C1 for `json/package.blood`, E1 for `toon/package.blood`.

## Derive: viable path confirmed with the real core types

[D0](derive.md) proved the deriver with a reduced copy of `Context` and `Error`. For A1 the same deriver was applied,
in a temporary copy of this repository, to `hemawire.Model` with the real `core/context.blood` and `core/model.blood`,
plus impls for `str`, `Vec<T>`, `Option<T>` and `std.Map<str, V>`. A second package derived `Order` and, through a
small JSON adapter:

- read and wrote `Vec<Order>` with a `u64` above 2^53, byte for byte;
- reported `$[1].id` for a wrong type in the second row;
- kept the member order of a `std.Map<str, u64>`;
- called a generic function with an explicit type argument and a defaulted options parameter, caught its error and
  added a position.

The temporary code is not committed. D2 turns it into `qa/derive_consumer/`. Enums, nested structs and Wasm were not
exercised.

**Fallback.** If derivation breaks for a needed shape, users write `impl hemawire.Model` by hand, with the same
signatures. Source generation is not planned for 0.1.0.

## Risks

| Risk | Effect | Handled by |
| --- | --- | --- |
| `toon-blood` is maintained elsewhere and targets Blood 0.0.25 | An upgrade of Blood can break the writer | Pinned commit. Its types never appear in our API, so it can be replaced |
| CI runs `--frozen` and `toon` gains a Git dependency | A clean runner may need `blood pkg fetch` first. Not tested | E1, then A2 |
| The reused writer on `wasm32-unknown` | Not tested | E2, A5 |
| `std.Map` is not seeded with randomness, as far as we know | Crafted keys may slow map building. Not measured | Member limit, R4 |
| Each declared field scans the object once | Cost grows with fields times members | Member limit, D5 measures |
| The limit defaults are choices, not measurements | Real data may need other values | C4, R4 |
| A default passed to `or_default` is built even when unused | Wasted work for expensive defaults | D3 |

## Commands

```sh
ci/install-blood.sh            # needs RUNNER_TEMP and GITHUB_PATH
blood check --frozen
blood test --frozen
ci/check.sh                    # what CI runs
ci/consumer.sh                 # after committing
```
