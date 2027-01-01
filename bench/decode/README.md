# TOON reader resource measurements (R4)

What the reader spends on the input shapes that stress it. There is no equivalent TOON reader to compare with
([protocol](../protocol.md)), so these figures describe growth, not speed.

```sh
bench/decode/run.sh   # Blood 0.0.30 and Clang on PATH; writes bench/decode/out/
```

## Record

One run of `run.sh` on 2027-01-01: code at `a8800a2`, Blood 0.0.30, Clang 18.1.3, `-O3`, Linux 6.18 x86_64,
shared virtual machine, Intel Xeon at 2.80 GHz with 4 threads, 15 GiB, 30 samples. Other load was not controlled.

| Shape | Input bytes | Median ms | Heap bytes per read | Peak RSS MiB |
| --- | ---: | ---: | ---: | ---: |
| `declared_1` (`[1]{a}:`, no rows) | 7 | 0.0007 | 2,664 | 1 |
| `declared_999999999999`, no rows | 18 | 0.0007 | 2,664 | 2 |
| `inline_10000` | 20,008 | 1.6 | 7,067,000 | 4 |
| `inline_100000` | 200,009 | 22 | 65,387,569 | 22 |
| `table_10000` | 60,013 | 7.9 | 23,029,785 | 14 |
| `table_100000` | 600,014 | 120 | 194,585,150 | 97 |
| `list_10000` | 60,008 | 2.0 | 6,995,816 | 4 |
| `list_100000` | 600,009 | 28 | 64,866,145 | 31 |
| `depth_001_values_100000` | 200,015 | 33 | 87,791,271 | 29 |
| `depth_064_values_100000` | 204,361 | 386 | 853,938,790 | 59 |
| `depth_126_values_100000` | 216,391 | 743 | 1,633,658,122 | 95 |
| `long_key_1000_paths` (64 KiB key) | 67,542 | 69 | 396,549,507 | 147 |
| `long_key_2000_paths` (64 KiB key) | 69,542 | 71 | 405,660,003 | 150 |

## Reading it

- **A declared length costs nothing.** `[999999999999]` and `[1]` take the same heap, byte for byte.
- **Length is close to linear.** Ten times the items, rows or values costs 10 to 15 times the time and heap.
- **Position paths stop at their budget.** Doubling the values under a 64 KiB key from 1000 to 2000 adds 2% of heap.
  The 64 MiB of paths are held twice at the end of a read, which is where the 150 MiB peak comes from.
- **Nesting multiplies the cost** ([#93](https://github.com/whoisclebs/hemawire/issues/93)). The same 100,000 values
  take 22 times longer under 126 objects than under one. A single run at the default size limit, 8.3 million values
  in 16.6 MB, took 4.4 s at depth 1 and 106 s at depth 126, with a peak of 1.2 to 1.4 GiB in both.

## What this does not cover

Writing, typed decoding, Wasm, cold disk reads and permissive mode. The limits bound the input, not the memory of the
result: plan for about 90 bytes of peak memory per input byte for a long list of small numbers.
