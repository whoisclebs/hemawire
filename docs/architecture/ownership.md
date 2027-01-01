# Who edits which files

The backlog gives each task a write scope. These are the scopes with the corrections that A1 needs. Tasks that run
at the same time must not share a file.

## Until the first contract check (A2)

| Task | Issue | Files | Note |
| --- | --- | --- | --- |
| C1 | #10 | `core/value*`, `core/error*`, `core/context*`, `core/model*`, `json/package.blood` | `Limits`, `check_tree`, field helpers, dependency by name |
| D1 | #11 | `core/derive_schema*`, `core/derive_attrs*` | `Attrs` lives here |
| E1 | #12 | `toon/emit_scalar*`, `toon/emit_options*`, `toon/package.blood`, `package.lock` | Adds `toon-blood`, and the core by name. Scalars and quoting go through it, not rewritten. Integers only until C3 |
| R1 | #13 | `toon/scan*`, `toon/read_options*` | |
| Q1 | #14 | `qa/runner/`, `qa/corpus/`, `.github/workflows/verify.yml` | Mock adapters until J1 |
| X1 | #15 | `bench/datasets/`, `bench/protocol.md` | |
| J1 | #16 | `json/value*`, `json/options*` | After C1 |
| C2 | #17 | `core/scalar*`, `core/collection*`, `core/optional*` | After C1. Includes `std.Map<str, V>` |

E1, R1 and J1 declare their own options types. None of them edits `core/`.

## From A2 on

| Task | Issue | Files | Note |
| --- | --- | --- | --- |
| D2 | #19 | `core/derive*`, `qa/derive_consumer/` | May add the `@deriver` annotation to `core/model.blood` |
| J2 | #20 | `json/typed*`, `json/mapper*` | |
| C3 | #21 | `core/number*`, `docs/numbers.md` | `canonical_number`, starting from the [E0 prototype](../../experiments/toon_encode/number.blood) |
| E2 | #22 | `toon/emit_document*`, `toon/emit_table*` | `encode_value`. Integers only until C3 is merged |
| R2 | #23 | `toon/read_document*`, `toon/read_table*` | `decode_value*` and `Located` |
| Q2 | #24 | `qa/cross/`, `qa/golden/` | |
| X2 | #25 | `examples/orders/` | |
| A3 | #26 | `toon/typed*`, `qa/gates/smoke/`, `docs/gates/02.md` | `hemawire_toon.decode` and `encode` |

Later tasks keep the scopes in their issues.

## Shared files

`workspace.blood`, `core/package.blood`, `README*.md`, `ci/` and `.github/workflows/ci.yml` belong to the integrator.
A task that needs a change there says so in its PR, and keeps the change to that need.
