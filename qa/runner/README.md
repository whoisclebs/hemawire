# Fixture runner

Scores a codec against the pinned TOON and JSON suites listed in [`qa/inventory`](../inventory). The runner is its own
Blood workspace and imports no HemaWire package: it talks to a codec through an **adapter program**.

```sh
qa/runner/check.sh    # tests, self-test with simulated adapters, then the pinned suites (needs network)
```

## Running a codec

```sh
cd qa/runner && blood build runner.main -o build/runner && cd ../..
qa/corpus/fetch.sh
qa/runner/build/runner --format json --inventory qa/inventory/json.json --corpus build/corpus/json \
    --adapter PATH/TO/ADAPTER --report build/report-json.json --commit "$(git rev-parse HEAD)" --blood 0.0.30
```

Without `--adapter` every case is `pending`. Other options: `--adapter-arg ARG` (repeatable), `--timeout-ms N`
(default 5000) and `--work DIR` (default `build/work`).

The runner exits with 0 when no case failed, 1 when a case failed and 2 when it could not start, for example when a
fixture differs from its inventory digest or asks for an option the runner does not know. Exit 0 is not a conformance
claim: check `complete` and the pending counts.

## Adapter protocol

One process runs per case, with `[ARG..] <operation> <input file> <indent> <delimiter> <strict>`.

| Field | Values |
| --- | --- |
| operation | `toon-encode` (input is JSON, print TOON), `toon-decode` (input is TOON, print JSON), `json-parse` |
| input file | Raw bytes. JSON suite inputs are the corpus files themselves, so some are not UTF-8 |
| indent, delimiter, strict | A number, `comma`, `tab` or `pipe`, `true` or `false` |

| Exit | Meaning |
| --- | --- |
| 0 | Accepted. Standard output is the result |
| 3 | Rejected with a diagnostic of the codec's own |
| 4 | Operation not implemented: the case stays `pending` |
| anything else, a signal or a timeout | Crash: the case is `failed`, also when an error was expected |

In Blood, `pub fn main() -> u8` returns these codes. A trap exits with 101 and an uncaught failure with 1.
[`mock.blood`](mock.blood) is a small example.

## Scoring

- TOON encode output must match the expected text byte for byte.
- TOON decode output is compared as data. Numbers compare by value on their digits, and object members must keep
  their order.
- Expected errors are counted in their own directions (`decode-error`, `reject`).
- `i_` JSON cases are `informational`, with `accept` or `reject` observed, and have no pass rate.

[`sample-report.json`](sample-report.json) is the report of the deliberately wrong adapter on the
[self-test corpus](../corpus/selftest). Its fixtures are HemaWire's own, not part of either suite. After changing one,
run `node qa/corpus/selftest/generate.mjs`.
