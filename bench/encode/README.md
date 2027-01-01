# Writer cost by input shape (E4)

`bench/encode/run.sh`, with Blood and Clang on `PATH`, writes to `bench/encode/out/` (not committed).
[results/](results/) holds the raw record of one run of the script: `env.txt`, the output size of every input in
`sizes.tsv`, and `blood bench --json` three times over.

Everything here is `hemawire_toon.encode_value` on a value built before the timed loop, in a release build, with no
I/O. It follows [the protocol](../protocol.md). The machine was a shared virtual one and single runs differ by up to
a factor of two, so read the figures as shapes and orders of magnitude. They are not speed claims.

## Inputs

A list of 100, 1000 or 10000 rows with 2, 8 or 32 columns. `Uniform` rows make a table. `LastDiffers` and
`FirstDiffers` hold the same rows, one of which has an extra column, at the end or at the start, so both are written
as a list. `Plain` and `Escaped` are tables of strings of one length, without and with quoting. Depth 1 and 3 move
the same 8 leaves into nested column groups.

## Results

Milliseconds, median of the three runs with the lowest and highest.

| 10000 rows | 2 columns | 8 columns | 32 columns |
| --- | --- | --- | --- |
| Table | 25.8 (15.8 to 27.2) | 37.7 (35.3 to 57.9) | 151 (151 to 154) |
| List, last row differs | 15.9 (15.6 to 29.0) | 37.4 (36.9 to 58.9) | 154 (153 to 258) |
| List, first row differs | 14.8 (14.6 to 15.4) | 35.2 (33.5 to 35.3) | 142 (139 to 220) |

| 10000 rows, 8 columns | Depth 0 | Depth 1 | Depth 3 |
| --- | --- | --- | --- |
| Table | 37.7 | 86.5 | 98.4 |
| List, last row differs | 37.4 | 61.4 | 102 |

| 10000 rows, 8 string columns | Time | Bytes written |
| --- | --- | --- |
| Plain | 25.9 (23.8 to 39.5) | 740033 |
| Escaped | 30.2 (24.3 to 35.3) | 1140033 |

| Part, 10000 rows, 8 columns | Table | List, last row differs | Allocations |
| --- | --- | --- | --- |
| `hemawire.check_tree` alone | 6.6 | 6.4 | 220 thousand |
| `toon.encode` alone, on a tree built beforehand | 4.8 | 5.3 | about 20 |
| All of `encode_value` | 37.7 | 37.4 | 440 thousand |

## What they show

- **The form changes with the last row alone.** The same rows are a table of 1380033 bytes, or a list of 2000017 bytes
  when only the last one differs. `run.sh` fails if an input is not in the form its name says.
- **Choosing the form is not a measurable cost.** A differing last row makes the writer read every row before it
  gives up, and a differing first row stops it at the second. The two differ by less than the runs differ among
  themselves.
- **Time follows rows times columns**, not the form.
- **Most of the time is spent before the writer.** For 10000 rows of 8 columns, writing alone takes about 5 ms of
  37. The check takes about 6.5 ms. The rest, by subtraction, is the copy of the tree into the writer's own type,
  which was not timed alone. It is the place to look if encoding has to get faster.
- **Column groups cost**: three levels take about 2.6 times as long as none, for a table of the same size.
- **Escaping is not visible** above the noise at this size.

## Discrepancies

None. [The generative tests](../../qa/encode_properties/README.md) found no difference between the writer and the
expected text, so there is no reproducer.
