# Pinned toolchain and references

`references.json` is the inventory from the project plan, copied unchanged. Its notes are in Portuguese. Its test counts are inventory figures. They do not mean that any external case was run.

## Verified revisions

Checked on 2027-01-01 with `git ls-remote` for tags and the `LICENSE` file at each pinned commit.

| Repository | Tag | Commit | License | Role |
| --- | --- | --- | --- | --- |
| [anomalyco/blood](https://github.com/anomalyco/blood) | `v0.0.30` | `c28f09053cb2fdabfd3bd6ee6aa8222ad3614309` | MIT | Compiler and standard library |
| [toon-format/spec](https://github.com/toon-format/spec) | `v4.4.0` | `d09c3d33e37389345a74bd96981eb96dd9be6c5e` | MIT | TOON 4.4 specification and fixtures |
| [nst/JSONTestSuite](https://github.com/nst/JSONTestSuite) | none pinned | `1ef36fa01286573e846ac449e8683f8833c5b26a` | MIT | JSON syntax corpus |
| [toon-format/toon](https://github.com/toon-format/toon) | `v4.4.0` | `92d7fc6d8af920afc99d1b6533cfc976c472fe7d` | MIT | Comparison only |
| [m-srk/sera](https://github.com/m-srk/sera) | none pinned | `d119c978bf722bf4be2978e61433478303295a83` | MIT | Comparison only |
| [davidbasilefilho/toon-blood](https://github.com/davidbasilefilho/toon-blood) | `v0.1.0` | `eb945b8690ad6e22d0ce70709af8184fc415ddce` | Apache-2.0 | Comparison only |

JSON follows [RFC 8259](https://www.rfc-editor.org/rfc/rfc8259).

## Dependency inventory

| Member | Package | Dependencies | Capabilities |
| --- | --- | --- | --- |
| `core/` | `hemawire` | Blood standard library | none |
| `json/` | `hemawire_json` | `hemawire` | none |
| `toon/` | `hemawire_toon` | `hemawire` | none |
| `examples/` | `orders` (test consumer) | `hemawire` | `Fs`, `Stdio` |

There are no third-party packages. `package.lock` has an empty `deps` list.

Build and test tools are the Blood release archive (SHA-256 in [`ci/blood.sha256`](../../ci/blood.sha256)), Clang 16 or later, `wasm-ld` and Node.js. The last three are not pinned. The log in this directory records the versions used.

## Reproduce

Install Blood on Linux x86-64 into an empty directory, then verify the workspace from the repository root.

```sh
export RUNNER_TEMP=$(mktemp -d) GITHUB_PATH=$(mktemp)
ci/install-blood.sh
export PATH=$(cat "$GITHUB_PATH"):$PATH
ci/toolchain/verify.sh
```

Per member:

| Member | Commands |
| --- | --- |
| `core` | `blood check core --frozen`, `blood test core --frozen` |
| `json` | `blood check json --frozen`, `blood test json --frozen` |
| `toon` | `blood check toon --frozen`, `blood test toon --frozen` |
| `examples` | `blood check examples --frozen`, `blood test examples --frozen`, `blood run orders.main --frozen` |

The libraries have no entry point, so `blood build` applies only to the consumer. `ci/check.sh` runs the full native and WebAssembly checks. [`clean-install.log`](clean-install.log) is the output of the commands above in a fresh clone.
