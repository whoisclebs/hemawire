# Independent reproduction of the release candidate (Q5)

```sh
qa/release/run.sh <full commit id> [ci log]...
```

[run.sh](run.sh) clones the commit from GitHub with an empty `HOME` and `TMPDIR`, downloads the pinned compiler
again, runs [gate A5](../../docs/gates/04.md) and writes `build/release/report.md` with the platform, the
dependencies, the revisions, the totals and the blockers.

Pass the logs of three CI jobs of the same commit to compare totals: `candidate`, the conformance `matrix` and one
`platforms` job. Download each with `gh api repos/whoisclebs/hemawire/actions/jobs/<job id>/logs`.

A crash never counts as an expected error. [crash.sh](crash.sh) runs the pinned suites against adapters that exit
with 1 or 101, die by a signal or hang, and requires that no case passes. The run also fails when any compiler
process ends with something other than 0 or 1.
