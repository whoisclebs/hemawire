# TOON reader resource measurements (R4)

What the reader spends on the input shapes that stress it. There is no equivalent TOON reader to compare with
([protocol](../protocol.md)), so these figures describe growth, not speed.

```sh
bench/decode/run.sh   # Blood 0.0.30 and Clang on PATH; writes bench/decode/out/
```

## Record

One run of `run.sh` on 2027-01-01: code at `361dd78` with the fix for #93, Blood 0.0.30, Clang 18.1.3, `-O3`, Linux 6.18 x86_64,
shared virtual machine, Intel Xeon at 2.80 GHz with 4 threads, 15 GiB, 30 samples. Other load was not controlled.

| Shape | Input bytes | Median ms | Heap bytes per read | Peak RSS MiB |
| --- | ---: | ---: | ---: | ---: |
| `declared_1` (`[1]{a}:`, no rows) | 7 | 0.0007 | 2,664 | 2 |
| `declared_999999999999`, no rows | 18 | 0.0007 | 2,664 | 2 |
| `inline_10000` | 20,008 | 1.4 | 5,903,068 | 4 |
| `inline_100000` | 200,009 | 21 | 54,076,757 | 21 |
| `table_10000` | 60,013 | 5.4 | 15,854,333 | 10 |
| `table_100000` | 600,014 | 93 | 126,763,618 | 67 |
| `list_10000` | 60,008 | 1.8 | 5,831,884 | 5 |
| `list_100000` | 600,009 | 25 | 53,555,333 | 27 |
| `depth_001_values_100000` | 200,015 | 21 | 54,079,219 | 21 |
| `depth_064_values_100000` | 204,361 | 36 | 94,189,006 | 41 |
| `depth_126_values_100000` | 216,391 | 44 | 159,124,570 | 59 |
| `long_key_1000_paths` (64 KiB key) | 67,542 | 41 | 264,984,395 | 75 |
| `long_key_2000_paths` (64 KiB key) | 69,542 | 37 | 271,042,251 | 77 |

## Reading it

- **A declared length costs nothing.** `[999999999999]` and `[1]` take the same heap, byte for byte.
- **Length is close to linear.** Ten times the items, rows or values costs 10 to 15 times the time and heap.
- **Position paths stop at their budget.** Doubling the values under a 64 KiB key from 1000 to 2000 adds 2% of heap.
  The peak of about 75 MiB is the 64 MiB of paths.
- **Nesting no longer multiplies the cost** ([#93](https://github.com/whoisclebs/hemawire/issues/93)). A finished
  value is moved into its parent instead of copied. At the default size limit, 8.3 million values in 16.6 MB, one
  read took:

  | Depth | Time before | Time after | Peak RSS before | Peak RSS after |
  | --- | ---: | ---: | ---: | ---: |
  | 1 object | 4.4 s | 2.6 s | 1392 MiB | 1055 MiB |
  | 126 objects | 106 s | 1.1 s | 1270 MiB | 915 MiB |

  Depth 126 is the faster of the two because its paths are long: the position budget runs out early, and the later
  values record no position.

## What this does not cover

Writing, typed decoding, Wasm, cold disk reads and permissive mode. The limits bound the input, not the memory of the
result: plan for about 65 bytes of peak memory per input byte for a long list of small numbers.
