# Tables

Written by `summarize.py` from 5 runs. Do not edit.

## Encoded size

| Set | JSON bytes | TOON bytes | TOON / JSON | `toon-blood` reader gives |
| --- | ---: | ---: | ---: | --- |
| `small` | 63 | 58 | 0.92 | same |
| `uniform_10` | 616 | 335 | 0.54 | different values |
| `uniform_1000` | 60926 | 30249 | 0.50 | different values |
| `uniform_10000` | 609973 | 303175 | 0.50 | different values |
| `mixed_10` | 243 | 297 | 1.22 | different values |
| `mixed_1000` | 23121 | 28017 | 1.21 | different values |
| `mixed_10000` | 230114 | 278947 | 1.21 | different values |
| `nested_10` | 1276 | 1344 | 1.05 | different values |
| `nested_1000` | 164299 | 155555 | 0.95 | different values |
| `nested_10000` | 1649534 | 1558567 | 0.94 | different values |

## JSON text to `std.json.Value`

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 109 ns | 109 ns to 243 ns | 168 ns | 577 | 2 | 368 B | 2.7 MB |
| `small` | HemaWire | 415 ns | 380 ns to 848 ns | 719 ns | 152 | 6 | 1.2 kB | 2.7 MB |
| `uniform_10` | std | 2.33 µs | 1.48 µs to 2.97 µs | 2.64 µs | 265 | 23 | 5.0 kB | 2.7 MB |
| `uniform_10` | HemaWire | 4.53 µs | 4.42 µs to 8.09 µs | 7.95 µs | 136 | 99 | 12.5 kB | 2.6 MB |
| `uniform_1000` | std | 321 µs | 208 µs to 433 µs | 413 µs | 190 | 2003 | 364.3 kB | 3.3 MB |
| `uniform_1000` | HemaWire | 433 µs | 417 µs to 890 µs | 584 µs | 141 | 9016 | 1.1 MB | 3.3 MB |
| `uniform_10000` | std | 2.44 ms | 2.37 ms to 4.19 ms | 4.26 ms | 250 | 20003 | 3.6 MB | 8.9 MB |
| `uniform_10000` | HemaWire | 5 ms | 4.81 ms to 11 ms | 7.85 ms | 122 | 90019 | 10.5 MB | 8.9 MB |
| `mixed_10` | std | 698 ns | 680 ns to 1.25 µs | 767 ns | 348 | 13 | 3.8 kB | 2.7 MB |
| `mixed_10` | HemaWire | 2.86 µs | 2.42 µs to 4.29 µs | 3.46 µs | 85 | 56 | 8.1 kB | 2.7 MB |
| `mixed_1000` | std | 107 µs | 92.9 µs to 189 µs | 151 µs | 216 | 952 | 285.0 kB | 3.0 MB |
| `mixed_1000` | HemaWire | 380 µs | 215 µs to 480 µs | 402 µs | 60.9 | 4564 | 632.0 kB | 3.0 MB |
| `mixed_10000` | std | 1.58 ms | 1.1 ms to 2.04 ms | 1.98 ms | 146 | 9493 | 3.6 MB | 6.3 MB |
| `mixed_10000` | HemaWire | 2.53 ms | 2.47 ms to 4.66 ms | 3.57 ms | 91.1 | 45500 | 7.1 MB | 6.5 MB |
| `nested_10` | std | 4.03 µs | 3.85 µs to 9.42 µs | 9.21 µs | 316 | 79 | 16.1 kB | 2.7 MB |
| `nested_10` | HemaWire | 24 µs | 12.3 µs to 30.8 µs | 26.8 µs | 53.2 | 264 | 36.4 kB | 2.7 MB |
| `nested_1000` | std | 1.01 ms | 978 µs to 1.03 ms | 1.28 ms | 163 | 8979 | 1.7 MB | 4.9 MB |
| `nested_1000` | HemaWire | 1.99 ms | 1.91 ms to 3.44 ms | 2.47 ms | 82.6 | 29933 | 4.0 MB | 5.1 MB |
| `nested_10000` | std | 16.8 ms | 16.1 ms to 27.1 ms | 25.7 ms | 98.1 | 90081 | 17.3 MB | 24.2 MB |
| `nested_10000` | HemaWire | 31.4 ms | 27.2 ms to 40.9 ms | 46.5 ms | 52.5 | 300293 | 40.1 MB | 24.2 MB |

## `std.json.Value` to JSON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 61 ns | 52 ns to 125 ns | 92 ns | 1.04e+03 | 1 | 72 B | 2.6 MB |
| `small` | HemaWire | 398 ns | 375 ns to 819 ns | 633 ns | 158 | 9 | 944 B | 2.7 MB |
| `uniform_10` | std | 1.01 µs | 865 ns to 1.78 µs | 1.61 µs | 612 | 1 | 624 B | 2.7 MB |
| `uniform_10` | HemaWire | 6.76 µs | 5.49 µs to 12 µs | 10.8 µs | 91.1 | 121 | 11.3 kB | 2.7 MB |
| `uniform_1000` | std | 97.3 µs | 87.1 µs to 156 µs | 144 µs | 626 | 1 | 60.9 kB | 3.2 MB |
| `uniform_1000` | HemaWire | 553 µs | 520 µs to 1.09 ms | 920 µs | 110 | 12001 | 1.1 MB | 3.2 MB |
| `uniform_10000` | std | 1.05 ms | 1.01 ms to 1.74 ms | 1.23 ms | 579 | 1 | 610.0 kB | 7.9 MB |
| `uniform_10000` | HemaWire | 6.15 ms | 5.98 ms to 10.7 ms | 8.87 ms | 99.2 | 120001 | 11.3 MB | 7.9 MB |
| `mixed_10` | std | 207 ns | 196 ns to 363 ns | 383 ns | 1.17e+03 | 1 | 264 B | 2.6 MB |
| `mixed_10` | HemaWire | 2.79 µs | 2.66 µs to 5.42 µs | 3.71 µs | 87 | 63 | 5.7 kB | 2.7 MB |
| `mixed_1000` | std | 54.2 µs | 30.1 µs to 65.6 µs | 59.7 µs | 426 | 1 | 23.1 kB | 2.9 MB |
| `mixed_1000` | HemaWire | 281 µs | 246 µs to 479 µs | 454 µs | 82.2 | 5605 | 528.2 kB | 3.0 MB |
| `mixed_10000` | std | 515 µs | 502 µs to 536 µs | 717 µs | 447 | 1 | 230.1 kB | 5.6 MB |
| `mixed_10000` | HemaWire | 2.62 ms | 2.58 ms to 5.09 ms | 3.16 ms | 87.8 | 55997 | 5.3 MB | 5.7 MB |
| `nested_10` | std | 1.91 µs | 1.86 µs to 2.1 µs | 2.5 µs | 667 | 1 | 1.3 kB | 2.7 MB |
| `nested_10` | HemaWire | 14.7 µs | 14.5 µs to 15.6 µs | 15.9 µs | 86.9 | 341 | 34.5 kB | 2.7 MB |
| `nested_1000` | std | 537 µs | 348 µs to 573 µs | 577 µs | 306 | 1 | 164.3 kB | 4.3 MB |
| `nested_1000` | HemaWire | 1.97 ms | 1.95 ms to 4.01 ms | 2.5 ms | 83.4 | 40881 | 4.2 MB | 4.3 MB |
| `nested_10000` | std | 5.19 ms | 4.88 ms to 7.03 ms | 6.37 ms | 318 | 1 | 1.6 MB | 18.6 MB |
| `nested_10000` | HemaWire | 26.6 ms | 23.9 ms to 38.7 ms | 40.7 ms | 61.9 | 410391 | 42.2 MB | 18.6 MB |

## JSON text to structs

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 84 ns | 41 ns to 108 ns | 92 ns | 746 | 0 | 0 B | 2.6 MB |
| `small` | Sera | 299 ns | 283 ns to 643 ns | 565 ns | 211 | 2 | 1.0 kB | 2.7 MB |
| `small` | HemaWire | 1.1 µs | 1.07 µs to 2.14 µs | 1.9 µs | 57.5 | 18 | 2.5 kB | 2.7 MB |
| `uniform_10` | std | 589 ns | 556 ns to 1 µs | 738 ns | 1.05e+03 | 3 | 1.4 kB | 2.7 MB |
| `uniform_10` | Sera | 2.05 µs | 2.03 µs to 3.93 µs | 3.43 µs | 301 | 10 | 8.7 kB | 2.7 MB |
| `uniform_10` | HemaWire | 17.1 µs | 13.2 µs to 27.6 µs | 27.9 µs | 36.1 | 302 | 30.8 kB | 2.7 MB |
| `uniform_1000` | std | 54.8 µs | 52.1 µs to 94 µs | 63.8 µs | 1.11e+03 | 9 | 82.8 kB | 3.3 MB |
| `uniform_1000` | Sera | 192 µs | 153 µs to 278 µs | 254 µs | 317 | 24 | 662.5 kB | 3.5 MB |
| `uniform_1000` | HemaWire | 1.36 ms | 1.32 ms to 2.71 ms | 2.69 ms | 44.7 | 29025 | 2.8 MB | 3.3 MB |
| `uniform_10000` | std | 1 ms | 699 µs to 1.09 ms | 1.09 ms | 608 | 13 | 1.3 MB | 8.6 MB |
| `uniform_10000` | Sera | 2.35 ms | 1.93 ms to 3.39 ms | 3.91 ms | 259 | 35 | 11.3 MB | 9.9 MB |
| `uniform_10000` | HemaWire | 21.7 ms | 14.1 ms to 26.9 ms | 25.5 ms | 28.1 | 290032 | 28.7 MB | 8.9 MB |
| `nested_10` | std | 1.36 µs | 1.25 µs to 2.34 µs | 2.5 µs | 938 | 13 | 3.8 kB | 2.7 MB |
| `nested_10` | Sera | 5.94 µs | 5.59 µs to 9.71 µs | 7.52 µs | 215 | 24 | 19.6 kB | 2.8 MB |
| `nested_10` | HemaWire | 38.9 µs | 38.2 µs to 40.4 µs | 43.5 µs | 32.8 | 881 | 98.3 kB | 2.7 MB |
| `nested_1000` | std | 263 µs | 257 µs to 458 µs | 332 µs | 624 | 1009 | 330.9 kB | 4.3 MB |
| `nested_1000` | Sera | 764 µs | 750 µs to 1.85 ms | 902 µs | 215 | 1027 | 2.8 MB | 5.1 MB |
| `nested_1000` | HemaWire | 5.59 ms | 5.46 ms to 10.9 ms | 6.31 ms | 29.4 | 103726 | 11.5 MB | 5.4 MB |
| `nested_10000` | std | 3.8 ms | 3.03 ms to 6.28 ms | 5.27 ms | 434 | 10013 | 4.1 MB | 19.5 MB |
| `nested_10000` | Sera | 14.4 ms | 11 ms to 16.4 ms | 16.7 ms | 114 | 10037 | 25.4 MB | 26.7 MB |
| `nested_10000` | HemaWire | 114 ms | 74.1 ms to 126 ms | 127 ms | 14.4 | 1041008 | 116.4 MB | 28.0 MB |

## Structs to JSON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 58 ns | 51 ns to 115 ns | 109 ns | 1.09e+03 | 1 | 72 B | 2.6 MB |
| `small` | Sera | 298 ns | 234 ns to 418 ns | 437 ns | 211 | 6 | 744 B | 2.7 MB |
| `small` | HemaWire | 1.16 µs | 582 ns to 1.23 µs | 1.23 µs | 54.5 | 16 | 2.0 kB | 2.7 MB |
| `uniform_10` | std | 822 ns | 759 ns to 1.61 µs | 1.21 µs | 750 | 1 | 624 B | 2.7 MB |
| `uniform_10` | Sera | 1.52 µs | 1.46 µs to 2.9 µs | 1.84 µs | 406 | 9 | 9.7 kB | 2.7 MB |
| `uniform_10` | HemaWire | 8.81 µs | 8.55 µs to 14.3 µs | 10.8 µs | 69.9 | 234 | 25.6 kB | 2.7 MB |
| `uniform_1000` | std | 75.2 µs | 73 µs to 143 µs | 136 µs | 810 | 1 | 60.9 kB | 3.3 MB |
| `uniform_1000` | Sera | 150 µs | 148 µs to 267 µs | 239 µs | 406 | 16 | 757.9 kB | 3.5 MB |
| `uniform_1000` | HemaWire | 1.78 ms | 899 µs to 1.88 ms | 1.86 ms | 34.2 | 23010 | 2.5 MB | 3.4 MB |
| `uniform_10000` | std | 1.11 ms | 822 µs to 1.45 ms | 1.4 ms | 548 | 1 | 610.0 kB | 8.6 MB |
| `uniform_10000` | Sera | 2.09 ms | 1.77 ms to 2.92 ms | 3.03 ms | 292 | 20 | 11.1 MB | 10.0 MB |
| `uniform_10000` | HemaWire | 12.8 ms | 10.2 ms to 17.3 ms | 19.7 ms | 47.5 | 230014 | 25.6 MB | 9.4 MB |
| `nested_10` | std | 2.76 µs | 1.75 µs to 4.22 µs | 3.13 µs | 462 | 1 | 1.3 kB | 2.7 MB |
| `nested_10` | Sera | 7.38 µs | 4.14 µs to 7.6 µs | 7.51 µs | 173 | 10 | 20.0 kB | 2.7 MB |
| `nested_10` | HemaWire | 46 µs | 25.8 µs to 56.4 µs | 46.9 µs | 27.7 | 717 | 84.8 kB | 2.7 MB |
| `nested_1000` | std | 402 µs | 255 µs to 455 µs | 426 µs | 408 | 1 | 164.3 kB | 4.4 MB |
| `nested_1000` | Sera | 891 µs | 608 µs to 1.24 ms | 1 ms | 184 | 17 | 2.6 MB | 5.1 MB |
| `nested_1000` | HemaWire | 7.55 ms | 7.33 ms to 7.64 ms | 7.8 ms | 21.8 | 85758 | 10.3 MB | 5.2 MB |
| `nested_10000` | std | 4.16 ms | 3.43 ms to 4.58 ms | 4.6 ms | 396 | 1 | 1.6 MB | 19.5 MB |
| `nested_10000` | Sera | 8.3 ms | 7.68 ms to 10.5 ms | 11 ms | 199 | 20 | 20.9 MB | 26.7 MB |
| `nested_10000` | HemaWire | 85.1 ms | 45.1 ms to 86.6 ms | 86.3 ms | 19.4 | 860833 | 103.6 MB | 26.9 MB |

## `std.json.Value` to TOON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | toon-blood | 966 ns | 866 ns to 1.23 µs | 1.03 µs | 60 | 10 | 3.1 kB | 2.7 MB |
| `small` | HemaWire | 2.5 µs | 1.44 µs to 2.59 µs | 2.65 µs | 23.2 | 21 | 4.3 kB | 2.7 MB |
| `uniform_10` | toon-blood | 5.89 µs | 4.43 µs to 9.75 µs | 8.23 µs | 56.9 | 61 | 30.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 16.6 µs | 14.6 µs to 28.3 µs | 25.6 µs | 20.2 | 251 | 46.1 kB | 2.7 MB |
| `uniform_1000` | toon-blood | 1.2 ms | 646 µs to 1.44 ms | 1.4 ms | 25.2 | 5024 | 3.0 MB | 6.1 MB |
| `uniform_1000` | HemaWire | 2.08 ms | 1.8 ms to 3.59 ms | 2.75 ms | 14.5 | 24024 | 4.6 MB | 6.0 MB |
| `uniform_10000` | toon-blood | 22.1 ms | 17.3 ms to 23 ms | 25.2 ms | 13.7 | 50032 | 32.1 MB | 36.4 MB |
| `uniform_10000` | HemaWire | 39.4 ms | 33.9 ms to 51.2 ms | 45.2 ms | 7.7 | 240032 | 48.0 MB | 36.4 MB |
| `mixed_10` | toon-blood | 2.55 µs | 2.44 µs to 4.53 µs | 3.08 µs | 116 | 32 | 16.1 kB | 2.7 MB |
| `mixed_10` | HemaWire | 8.4 µs | 8.01 µs to 13.7 µs | 12.7 µs | 35.4 | 136 | 24.8 kB | 2.7 MB |
| `mixed_1000` | toon-blood | 412 µs | 284 µs to 668 µs | 549 µs | 68 | 2172 | 1.5 MB | 4.3 MB |
| `mixed_1000` | HemaWire | 1.49 ms | 812 µs to 1.78 ms | 1.85 ms | 18.8 | 11380 | 2.3 MB | 4.3 MB |
| `mixed_10000` | toon-blood | 8.48 ms | 6.77 ms to 10.7 ms | 10.1 ms | 32.9 | 21520 | 17.6 MB | 20.0 MB |
| `mixed_10000` | HemaWire | 13.2 ms | 12.6 ms to 21.7 ms | 20.1 ms | 21.1 | 113512 | 25.5 MB | 20.0 MB |
| `nested_10` | toon-blood | 27.3 µs | 18.1 µs to 32.3 µs | 32.9 µs | 49.1 | 198 | 104.4 kB | 2.8 MB |
| `nested_10` | HemaWire | 81.3 µs | 46.7 µs to 82.8 µs | 88.5 µs | 16.5 | 713 | 152.3 kB | 2.8 MB |
| `nested_1000` | toon-blood | 10.9 ms | 9.55 ms to 12.6 ms | 12.2 ms | 14.3 | 21967 | 12.4 MB | 15.9 MB |
| `nested_1000` | HemaWire | 11.6 ms | 10.8 ms to 17.7 ms | 16.6 ms | 13.5 | 83787 | 18.3 MB | 16.0 MB |
| `nested_10000` | toon-blood | 109 ms | 96.4 ms to 129 ms | 115 ms | 14.4 | 220229 | 124.9 MB | 136.0 MB |
| `nested_10000` | HemaWire | 161 ms | 108 ms to 167 ms | 192 ms | 9.68 | 840814 | 183.6 MB | 136.0 MB |

## TOON writer alone, on its own tree built beforehand (less work than the table above)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | toon-blood | 295 ns | 291 ns to 298 ns | 405 ns | 197 | 5 | 504 B | 2.7 MB |
| `uniform_10` | toon-blood | 1.57 µs | 1.55 µs to 2.5 µs | 2.67 µs | 213 | 9 | 1.9 kB | 2.7 MB |
| `uniform_1000` | toon-blood | 181 µs | 154 µs to 292 µs | 314 µs | 167 | 15 | 98.8 kB | 6.0 MB |
| `uniform_10000` | toon-blood | 5.45 ms | 5.31 ms to 9.14 ms | 6.68 ms | 55.7 | 19 | 1.6 MB | 35.7 MB |
| `mixed_10` | toon-blood | 1.74 µs | 1.02 µs to 2.11 µs | 2 µs | 170 | 8 | 1.8 kB | 2.7 MB |
| `mixed_1000` | toon-blood | 160 µs | 80.2 µs to 206 µs | 162 µs | 175 | 15 | 98.8 kB | 4.4 MB |
| `mixed_10000` | toon-blood | 2.22 ms | 1.08 ms to 3.46 ms | 2.66 ms | 126 | 19 | 1.6 MB | 19.0 MB |
| `nested_10` | toon-blood | 11.4 µs | 6.35 µs to 12.6 µs | 12.8 µs | 117 | 21 | 8.2 kB | 2.7 MB |
| `nested_1000` | toon-blood | 1.08 ms | 971 µs to 2.8 ms | 1.63 ms | 144 | 1018 | 987.1 kB | 15.9 MB |
| `nested_10000` | toon-blood | 24 ms | 17.9 ms to 37 ms | 26.8 ms | 64.8 | 10021 | 8.3 MB | 135.1 MB |

## TOON text to `std.json.Value` (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 3.09 µs | 1.63 µs to 3.76 µs | 3.26 µs | 18.8 | 25 | 3.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 9.99 µs | 8.59 µs to 16.7 µs | 15.3 µs | 33.5 | 109 | 23.7 kB | 2.7 MB |
| `uniform_1000` | HemaWire | 976 µs | 833 µs to 1.58 ms | 1.18 ms | 31 | 6462 | 1.5 MB | 6.1 MB |
| `uniform_10000` | HemaWire | 16.8 ms | 12.2 ms to 20.9 ms | 22.7 ms | 18.1 | 64311 | 19.5 MB | 36.7 MB |
| `mixed_10` | HemaWire | 14.9 µs | 10.4 µs to 16.5 µs | 16 µs | 19.9 | 92 | 22.5 kB | 2.7 MB |
| `mixed_1000` | HemaWire | 1.02 ms | 744 µs to 1.49 ms | 1.41 ms | 27.4 | 6043 | 1.7 MB | 4.3 MB |
| `mixed_10000` | HemaWire | 9.4 ms | 8.66 ms to 16 ms | 16.8 ms | 29.7 | 59999 | 15.0 MB | 19.5 MB |
| `nested_10` | HemaWire | 43.2 µs | 41 µs to 44.3 µs | 70.3 µs | 31.1 | 520 | 109.1 kB | 2.9 MB |
| `nested_1000` | HemaWire | 8.81 ms | 6.22 ms to 17.1 ms | 11.7 ms | 17.6 | 53766 | 10.6 MB | 15.9 MB |
| `nested_10000` | HemaWire | 131 ms | 127 ms to 157 ms | 160 ms | 11.9 | 538088 | 111.9 MB | 134.4 MB |

## TOON text to structs (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 3.32 µs | 2.01 µs to 4 µs | 3.64 µs | 17.5 | 29 | 3.7 kB | 2.7 MB |
| `uniform_10` | HemaWire | 24.8 µs | 14.1 µs to 32.1 µs | 25.2 µs | 13.5 | 192 | 31.2 kB | 2.8 MB |
| `uniform_1000` | HemaWire | 2.22 ms | 1.36 ms to 2.81 ms | 2.49 ms | 13.6 | 14471 | 2.2 MB | 6.1 MB |
| `uniform_10000` | HemaWire | 17.2 ms | 16 ms to 29.8 ms | 30 ms | 17.6 | 144324 | 26.9 MB | 36.7 MB |
| `nested_10` | HemaWire | 68 µs | 55.2 µs to 130 µs | 93.9 µs | 19.8 | 797 | 137.9 kB | 2.9 MB |
| `nested_1000` | HemaWire | 15.4 ms | 8.11 ms to 15.8 ms | 15.7 ms | 10.1 | 86679 | 14.1 MB | 15.9 MB |
| `nested_10000` | HemaWire | 154 ms | 115 ms to 179 ms | 180 ms | 10.1 | 868413 | 147.7 MB | 134.4 MB |

## Structs to TOON text (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 1.65 µs | 1.56 µs to 3.26 µs | 2.79 µs | 35.1 | 28 | 5.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 18.4 µs | 17.8 µs to 34 µs | 27.1 µs | 18.2 | 364 | 60.4 kB | 2.8 MB |
| `uniform_1000` | HemaWire | 2.41 ms | 2.2 ms to 4.59 ms | 3.17 ms | 12.6 | 35033 | 5.9 MB | 6.2 MB |
| `uniform_10000` | HemaWire | 52.8 ms | 31.5 ms to 55.1 ms | 54.8 ms | 5.74 | 350045 | 62.3 MB | 37.5 MB |
| `nested_10` | HemaWire | 100 µs | 54.2 µs to 112 µs | 109 µs | 13.4 | 1089 | 202.6 kB | 2.9 MB |
| `nested_1000` | HemaWire | 21 ms | 17.5 ms to 26.8 ms | 22 ms | 7.42 | 128664 | 24.3 MB | 16.3 MB |
| `nested_10000` | HemaWire | 205 ms | 167 ms to 224 ms | 226 ms | 7.6 | 1291256 | 245.0 MB | 139.5 MB |

## Release build of one struct read and written once

| Program | Cache | Median s | Lowest to highest | Peak compiler RSS | Binary |
| --- | --- | ---: | ---: | ---: | ---: |
| `empty` | cold | 0.41 | 0.33 to 0.45 | 127.4 MB | 96.5 kB |
| `empty` | warm | 0.02 | 0.01 to 0.02 | 27.5 MB | 96.5 kB |
| `std_json` | cold | 0.58 | 0.57 to 1.89 | 198.6 MB | 180.1 kB |
| `std_json` | warm | 0.02 | 0.02 to 0.02 | 27.5 MB | 180.1 kB |
| `hemawire_json` | cold | 1.11 | 1.01 to 3.14 | 208.9 MB | 378.5 kB |
| `hemawire_json` | warm | 0.02 | 0.01 to 0.02 | 27.3 MB | 378.5 kB |
| `hemawire_toon` | cold | 1.09 | 1.09 to 2.70 | 212.4 MB | 332.3 kB |
| `hemawire_toon` | warm | 0.01 | 0.01 to 0.01 | 27.5 MB | 332.3 kB |
| `sera_json` | cold | 1.20 | 1.13 to 2.57 | 227.2 MB | 345.8 kB |
| `sera_json` | warm | 0.01 | 0.01 to 0.02 | 28.4 MB | 345.8 kB |
