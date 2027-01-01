# Cross-format tests (Q2, [#24](https://github.com/whoisclebs/hemawire/issues/24))

Both order conversions, checked against fixed files. The only bridge between JSON and TOON is `Vec<Order>`, from a
hand-written model.

```sh
qa/cross/run.sh     # Blood 0.0.30, Clang and Git
```

The script verifies [the digests](../golden/SHA256SUMS), copies the packages into a temporary workspace and runs the
tests on the VM and natively. Expectations are the [order fixtures](../../examples/fixtures), the deliberate
[mutations](../golden/mutations) and values typed by hand. None was produced by the code under test.

## Initial coverage

10 tests, 10 passed on the VM and 10 natively (Blood 0.0.30, Linux x86_64, `main` at `e847507`).

| Path or mismatch | Expectation | Result |
| --- | --- | --- |
| JSON to `Vec<Order>` to TOON | `orders.toon`, byte for byte, no final newline | Passed |
| TOON to `Vec<Order>` to JSON | `orders.json` without its final newline | Passed |
| Round trip, starting from each format | Same bytes, including `9007199254740993` and `João` | Passed |
| One digit of the ID changed, JSON and TOON | The model and the other format differ from the fixtures | Detected |
| ID as text with the same digits, JSON and TOON | `Type` at `$[0].id`, expected `u64`, found `str` | Detected |
| `bad-type.json` and `bad-type.toon` | `Type` at `$[1].total_cents`, found `str` | Detected |
| `out-of-range.json` | `Range` at `$[0].id` | Detected |

## Not covered

- The typed `decode` and `encode` of both adapters. The tests call the dynamic functions and the model.
- The line of a TOON model error (`expectativas.json` says line 3). Only a typed decode can fill it in.
- `short-row.toon` and `duplicate.json`, which belong to the reader and adapter tests.
- Other delimiters, indentation, decimals, nested values and Wasm.
- The external conformance suites, which [the fixture runner](../runner) scores.
