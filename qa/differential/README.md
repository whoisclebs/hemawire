# Added cases and differential comparison

Cases that the pinned TOON fixtures may leave uncovered, for `toon-spec: 4.4`: options, ordering, quoting, nested
fields and numeric precision. Each case in [`cases/toon-4.4.json`](cases/toon-4.4.json) names its specification
version and the item of the [conformance checklist](../checklists/toon-4.4-conformance.md) it belongs to.

```sh
qa/differential/run.sh    # Blood 0.0.30, Clang, Node and network access
```

The script builds the adapter of the [contracts gate](../gates/contracts) and installs the reference
[`@toon-format/toon` 4.4.0](https://github.com/toon-format/toon/tree/92d7fc6d8af920afc99d1b6533cfc976c472fe7d) from
the lock file.

## Who decides

The expected result is written from TOON 4.4. The reference is a second opinion, and only in the common domain. It is
not consulted when a case holds a number a double cannot stand for (above `2^53 − 1` in magnitude or with more than 15
significant digits), when the input is bytes, or when the case says why with `reference_reason`.

## Results

| Result | Meaning |
| --- | --- |
| passed | The output is the expected text, byte for byte, or an expected error happened |
| pending | The reader refuses the form as not supported. It is not a pass |
| known failure | Listed in the case with `known_failure`. It is not a pass |
| failed | Anything else. The script exits with 1 |

The script also exits with 1 when a known failure starts to pass, so that the case and the checklist are updated, and
when the reference differs from an expectation.

This is not a CI job: `.github/workflows/verify.yml` belongs to the integrator.
