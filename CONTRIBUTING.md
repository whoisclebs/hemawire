# Contributing to HemaWire

Welcome! English and Portuguese are both welcome. A small reproducible example is a useful contribution, even if you do not know Blood yet.

## First contributions

1. **Diagnostics** — Add a regression for a field name containing a backslash or a non-ASCII character in [the path tests](core/context_tests.blood). Pin the rendered path as a literal.
2. **Numbers** — Extend [the JSON contract tests](json/contract_tests.blood) with a nested repeated ID and assert its field path. Keep the ID as digits through the entire test.
3. **Fixtures** — Propose a pair of synthetic JSON and TOON orders that need a pipe delimiter. Include the relevant [TOON 4.4 section](https://github.com/toon-format/spec/blob/v4.4.0/SPEC.md) and preserve the final byte.

Check [existing issues](https://github.com/whoisclebs/hemawire/issues) first. For a new public API, share a sample call site and a failure case before implementing it.

## Working locally

Use Blood 0.0.30, Clang 16+ on Linux x86-64, `wasm-ld` from LLD and Node.js for the Wasm check. From the repository root, run the following.

```sh
blood pkg graph
blood check
blood lint
blood test
blood run orders.main
ci/check.sh
```

Use `blood test core` for a narrow loop. The property suite runs with `blood test --seeds 0:100`. If a property fails, run `blood test --replay TOKEN` with the printed token, then keep the reduced example as a regression. Filesystem tests need the native engine.

`ci/consumer.sh` verifies the README from a new directory by fetching the three packages at the current **committed** revision. Run it after committing changes. No GitHub token is required.

### Documentation

Every runnable block needs a test. In the README, code goes in the `manifest` and `demo` blocks that `ci/consumer.sh` runs. `README.pt-BR.md` and `README.es.md` carry the same code blocks, and the script fails when they differ, so update all three together. The examples of the guide run with `docs/guide/run.sh`, and the applications in `examples/consumer/` with `examples/consumer/verify.sh HEAD`.

A claim about compatibility links to the test or report that shows it. Do not claim a target, a conformance level or a saving that no test or measurement shows.

## Pull requests

Keep one change per PR. Explain the behavior, give a small input with the expected result and list the checks you ran. Use synthetic data only. Changes to a fixture should cite an independent expected result.

Use [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) for commits and the PR title. The title becomes the squash commit subject. Examples include `test(core): cover quoted field names` and `fix(json): reject repeated IDs`. For an incompatible change, add `!` and a `BREAKING CHANGE:` footer explaining the migration.

## Releases

The three packages share a version. The initial `0.0.0` is a development marker. After bootstrap, pushes to `main` run Release Please. Maintainers can also run it manually. GitHub Actions must have permission to create pull requests. Check the release PR's changelog, versions, installation example and compatibility claims before merging. Merging that PR triggers the tag and GitHub release. The first target is `v0.1.0`. The steps are in [docs/release](docs/release/README.md).
