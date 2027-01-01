# Independent reproduction of the release candidate (Q5)

- Commit: `0074bf9b721088fe22be5baae6420eca739eeba3faff73534063bc6cfeeeb0cd`, tree `0cf08b2e4ccf52e3f5a4947cd14b9666888eae934012c0a0f5f8cf99a34d08ce`
- Verdict: **final**, reproduced, no blocker found. The review of #115 ended with no change to library code.
- Platform: Ubuntu 24.04.5 LTS, kernel 6.18.44-fc-v5796, x64, 4 CPUs
- Blood 0.0.30; Ubuntu clang version 18.1.3 (1ubuntu1); Ubuntu LLD 18.1.3; Node v22.24.0; git version 2.43.0
- Compiler archive checksum file: 634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab  blood-0.0.30-linux-x86_64.tar.gz
- TOON suite `d09c3d33e37389345a74bd96981eb96dd9be6c5e`, JSONTestSuite `1ef36fa01286573e846ac449e8683f8833c5b26a`
- Reference codec: @toon-format/toon 4.4.0
- toon: commit `eb945b8690ad6e22d0ce70709af8184fc415ddce`, `blake3:4b1fb42dd6deac428a2365987c84f45325f7de485713237be6f20eeb9e5206c3`

## Totals

- check check: pass (ci/check.sh)
- check readme-install: pass (ci/consumer.sh)
- check toolchain: pass (ci/toolchain/verify.sh)
- check runner: pass (qa/runner/check.sh)
- check contracts: pass (qa/gates/contracts/run.sh)
- check smoke: pass (qa/gates/smoke/run.sh)
- check conformance: pass (qa/gates/conformance/run.sh)
- check cross: pass (qa/cross/run.sh)
- check json: pass (qa/json/run.sh)
- check read-properties: pass (qa/read_properties/run.sh)
- check properties: pass (qa/properties/run.sh)
- check guide: pass (docs/guide/run.sh)
- check apps-candidate: pass (examples/consumer/verify.sh HEAD)
- check apps-pinned: pass (examples/consumer/verify.sh)
- check rc: pass (qa/gates/rc/checks.sh)
- tests ok listed=0 picked=227 executed=227 passed=227 failed=0 skipped=0 refused=0
- tests ok listed=0 picked=6 executed=6 passed=6 failed=0 skipped=221 refused=0
- tests ok listed=0 picked=3 executed=3 passed=3 failed=0 skipped=0 refused=0
- tests ok listed=0 picked=6 executed=6 passed=6 failed=0 skipped=0 refused=0
- tests ok listed=0 picked=18 executed=18 passed=18 failed=0 skipped=0 refused=0
- tests ok listed=0 picked=2 executed=2 passed=2 failed=0 skipped=1 refused=0
- tests ok listed=0 picked=4 executed=4 passed=4 failed=0 skipped=0 refused=0
- tests ok listed=0 picked=227 executed=4 passed=227 failed=0 skipped=0 refused=0 cached=223
- conformance | TOON | encode | 160 |
- conformance | TOON | decode-value | 246 |
- conformance | TOON | decode-error | 158 |
- conformance | JSON | accept | 95 |
- conformance | JSON | reject | 188 |
- conformance | JSON | implementation-defined | 35 |
- conformance | TOON, added cases | | 88 |
- Requirements: 36 of 37 met. Deliberate exception, not met: E12

Compared with CI: 24 totals.

## Abnormal terminations

- Compiler processes recorded: 193, of which 0 ended other than with 0 or 1.

```
fetched toon at d09c3d33e37389345a74bd96981eb96dd9be6c5e
fetched json at 1ef36fa01286573e846ac449e8683f8833c5b26a
ok: built runner.main -> /tmp/tmp.OoFV2UzVSY/tmp/tmp.MdXmIIi3Z2/runner
control toon: 158 expected errors pass when the adapter refuses
error toon: 0 passed, 564 failed
trap toon: 0 passed, 564 failed
segfault toon: 0 passed, 564 failed
killed toon: 0 passed, 564 failed
hang toon: 0 passed, 564 failed
control json: 188 expected errors pass when the adapter refuses
error json: 0 passed, 318 failed
trap json: 0 passed, 318 failed
segfault json: 0 passed, 318 failed
killed json: 0 passed, 318 failed
hang json: 0 passed, 318 failed
added cases: 31 expected errors accept only exit 3
```

## Blockers

None.

## Compared with the run before #112

Same command on `1a08fbd`, before the performance change (#115, merged as `0074bf9`):

- The 15 checks and the conformance counts are the same.
- Workspace tests went from 204 to 227. No line of an existing test or expected output was removed or changed;
  `ci/consumer.sh` changed with the new README and now also checks the translated ones.

## Platforms

Only Linux x86-64 was reproduced here. In CI for `0074bf9`, Linux arm64 passed. The macOS job never got a runner
(GitHub: "The job was not acquired by Runner of type hosted"), so that run shows as failed. macOS passed on
`db63bf1`, the last commit of #115, which has the same tree.

## Known limits found or confirmed here

- A derived struct with many fields does not compile: the deriver exceeds its step budget
  (`step_budget_exceeded`). In a struct of `u64` fields, 170 compile and 176 do not, on `1a08fbd` and on
  `0074bf9` alike, so #115 did not cause it.
- `0074bf9` did not get a macOS runner in CI (see Platforms).
- For the added TOON cases, the crash check reads `qa/differential/compare.mjs` (only exit 3 counts as an error)
  rather than running each case against a crashing adapter.
