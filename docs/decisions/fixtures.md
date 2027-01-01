# Reference suites and conformance reports

Status: inventory for task Q0 ([issue #7](https://github.com/whoisclebs/hemawire/issues/7)). No external case has been run.

## Pinned sources

| Suite | Revision | License |
| --- | --- | --- |
| [toon-format/spec](https://github.com/toon-format/spec/tree/d09c3d33e37389345a74bd96981eb96dd9be6c5e/tests) | `d09c3d33e37389345a74bd96981eb96dd9be6c5e`, tag `v4.4.0`, spec 4.4 (Working Draft, 2026-10-08) | MIT, © 2025-PRESENT Johann Schopplich |
| [nst/JSONTestSuite](https://github.com/nst/JSONTestSuite/tree/1ef36fa01286573e846ac449e8683f8833c5b26a/test_parsing) | `1ef36fa01286573e846ac449e8683f8833c5b26a`, no tag used | MIT, © 2016 Nicolas Seriot |

No fixture is copied into this repository. The inventory holds paths, options, sizes and SHA-256 digests. A change that vendors fixture content must copy the upstream `LICENSE` next to it.

## Inventory

| File in `qa/inventory/` | Content |
| --- | --- |
| [sources.json](../../qa/inventory/sources.json) | Pinned revisions, licenses and expected counts |
| [toon.json](../../qa/inventory/toon.json) | 23 files with digests and 564 cases: 160 encode and 404 decode (246 expected values, 158 expected errors) |
| [json.json](../../qa/inventory/json.json) | 318 `test_parsing` cases: 95 `y_`, 188 `n_`, 35 `i_` |

Regenerate or verify it with Node.js 22 and Git:

```sh
node qa/inventory/generate.mjs          # fetch the pinned revisions and rewrite
node qa/inventory/generate.mjs --check  # fail if the committed inventory differs
```

To work offline, pass `--toon-repo DIR --json-repo DIR` with clones that contain the pinned commits. The online mode also checks that the remote `v4.4.0` tag still names the pinned commit. Offline mode does not.

The script stops if a count, a license notice or a fixture category differs from `sources.json`, or if a case needs a spec newer than 4.4. `transform` cases in JSONTestSuite are out of scope.

## Case identifiers

- **TOON:** `<path>#<index>`, where `index` is the zero-based position in the file's `tests` array, for example `tests/fixtures/decode/numbers.json#0`. Upstream says names and descriptions are prose that may be rewritten.
- **JSON:** the path, for example `test_parsing/y_array_empty.json`.

An identifier is stable only within one revision. Moving a pin means regenerating the inventory and reviewing the diff.

## Report per format

Each format produces its own report. It names the format, the suite revision, the HemaWire commit and the Blood version, and gives every inventory ID exactly one status.

| Status | Meaning |
| --- | --- |
| `pending` | Not executed. Every inventory entry starts here |
| `passed` | Executed and met the expectation |
| `failed` | Executed and did not meet it, including a crash or a timeout |
| `informational` | Executed JSON `i_` case, with the observed `accept` or `reject` and the reason |

A crash or a timeout on an `i_` case is `failed`, because either choice the suite allows must be made cleanly.

| Format | Groups | Totals reported in each group |
| --- | --- | --- |
| TOON | encode (160), decode values (246), decode errors (158) | `passed`, `failed`, `pending` |
| JSON | accept (95), reject (188) | `passed`, `failed`, `pending` |
| JSON | implementation-defined (35) | `informational`, `failed`, `pending` |

A pass rate is `passed / (passed + failed)` within one group and is shown with the group's `pending` count. `i_` cases never enter a pass rate. A run with any `pending` case is partial and must not be described as conformant.

## Notes for the fixture runner

- Apply each case's `options`. An absent `strict` means `true`, an absent `indentSize` means 2 and an absent `delimiter` means a comma.
- Read JSONTestSuite inputs as bytes. Some are not valid UTF-8.
- Do not load TOON fixtures through a parser that turns numbers into `f64`, because that can change an expectation before the codec sees it.
- Fixtures cannot express every requirement. Upstream leaves host-type normalization and ill-formed UTF-8 to local tests.
