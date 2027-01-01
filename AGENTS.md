# Working on HemaWire

- Use the Blood version in `workspace.blood`. Run commands at the repository root.
- Read [the core contract](docs/architecture.md) before changing public APIs.
- Keep `core`, `json` and `toon` at `caps: []`. Each adapter may depend on `core`. Keep the two adapters independent.
- Implement `hemawire.Model` over `std.json.Value`. Traverse ordered members before resolving duplicate keys. Keep integer tokens exact and never pass IDs through `f64`.
- Preserve `Context` segments and attach coordinates only when known. Never put a document or raw field value in an error.
- Keep I/O in callers. The example needs `std.sys.Fs`, with `std.sys.SystemFs` on the host and `std.sys.MemFs` under `provide`. Supply a live and deterministic layer for each new service. Scope concurrent work with `std.tasks`.
- Add a focused `*_tests.blood` case, including the failure path. Use `std.Tape` for properties and `verify` for future finite state machines. Preserve fixture bytes.
- Run `blood check`, `blood lint`, `blood test` and `ci/check.sh`. After committing, run `ci/consumer.sh` to fetch that commit into a clean project.
- Use Conventional Commits. Keep release versions synchronized through Release Please. Report only the targets and conformance suites actually run.
