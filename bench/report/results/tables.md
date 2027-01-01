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
| `small` | std | 91 ns | 89 ns to 134 ns | 129 ns | 695 | 2 | 368 B | 2.6 MB |
| `small` | HemaWire | 326 ns | 317 ns to 336 ns | 375 ns | 193 | 6 | 1.2 kB | 2.7 MB |
| `uniform_10` | std | 1.18 µs | 1.17 µs to 1.46 µs | 1.37 µs | 523 | 23 | 5.0 kB | 2.7 MB |
| `uniform_10` | HemaWire | 5.55 µs | 3.82 µs to 5.94 µs | 5.67 µs | 111 | 99 | 12.5 kB | 2.8 MB |
| `uniform_1000` | std | 257 µs | 173 µs to 298 µs | 282 µs | 237 | 2003 | 364.3 kB | 3.3 MB |
| `uniform_1000` | HemaWire | 414 µs | 395 µs to 628 µs | 533 µs | 147 | 9016 | 1.1 MB | 3.3 MB |
| `uniform_10000` | std | 2.28 ms | 1.93 ms to 3.02 ms | 2.49 ms | 267 | 20003 | 3.6 MB | 9.0 MB |
| `uniform_10000` | HemaWire | 4.41 ms | 4.28 ms to 4.93 ms | 5.53 ms | 138 | 90019 | 10.5 MB | 9.0 MB |
| `mixed_10` | std | 536 ns | 520 ns to 921 ns | 611 ns | 454 | 13 | 3.8 kB | 2.7 MB |
| `mixed_10` | HemaWire | 2.22 µs | 2.14 µs to 3.18 µs | 2.95 µs | 110 | 56 | 8.1 kB | 2.7 MB |
| `mixed_1000` | std | 78.9 µs | 76.9 µs to 135 µs | 87.6 µs | 293 | 952 | 285.0 kB | 3.1 MB |
| `mixed_1000` | HemaWire | 215 µs | 204 µs to 293 µs | 248 µs | 107 | 4564 | 632.0 kB | 3.1 MB |
| `mixed_10000` | std | 1.01 ms | 985 µs to 2.6 ms | 1.21 ms | 229 | 9493 | 3.6 MB | 6.3 MB |
| `mixed_10000` | HemaWire | 2.37 ms | 2.27 ms to 3.05 ms | 2.84 ms | 97.2 | 45500 | 7.1 MB | 6.5 MB |
| `nested_10` | std | 3.15 µs | 3.06 µs to 3.4 µs | 3.96 µs | 405 | 79 | 16.1 kB | 2.8 MB |
| `nested_10` | HemaWire | 11.4 µs | 11.1 µs to 11.9 µs | 12.5 µs | 112 | 264 | 36.4 kB | 2.8 MB |
| `nested_1000` | std | 852 µs | 795 µs to 986 µs | 892 µs | 193 | 8979 | 1.7 MB | 4.9 MB |
| `nested_1000` | HemaWire | 1.83 ms | 1.75 ms to 2.02 ms | 2.53 ms | 89.6 | 29933 | 4.0 MB | 5.1 MB |
| `nested_10000` | std | 10.7 ms | 9.71 ms to 15.9 ms | 13.5 ms | 155 | 90081 | 17.3 MB | 24.2 MB |
| `nested_10000` | HemaWire | 20.6 ms | 19.9 ms to 31.5 ms | 25.9 ms | 80.1 | 300293 | 40.1 MB | 24.2 MB |

## `std.json.Value` to JSON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 43 ns | 43 ns to 64 ns | 52 ns | 1.46e+03 | 1 | 72 B | 2.6 MB |
| `small` | HemaWire | 305 ns | 289 ns to 512 ns | 360 ns | 206 | 9 | 944 B | 2.7 MB |
| `uniform_10` | std | 703 ns | 662 ns to 1.02 µs | 1.03 µs | 877 | 1 | 624 B | 2.7 MB |
| `uniform_10` | HemaWire | 4.5 µs | 4.17 µs to 6.89 µs | 5.94 µs | 137 | 121 | 11.3 kB | 2.7 MB |
| `uniform_1000` | std | 71.8 µs | 70.9 µs to 115 µs | 96.1 µs | 849 | 1 | 60.9 kB | 3.2 MB |
| `uniform_1000` | HemaWire | 453 µs | 398 µs to 646 µs | 648 µs | 135 | 12001 | 1.1 MB | 3.2 MB |
| `uniform_10000` | std | 1.06 ms | 943 µs to 2.53 ms | 1.2 ms | 573 | 1 | 610.0 kB | 8.0 MB |
| `uniform_10000` | HemaWire | 4.72 ms | 4.29 ms to 5.68 ms | 6 ms | 129 | 120001 | 11.3 MB | 8.0 MB |
| `mixed_10` | std | 162 ns | 158 ns to 240 ns | 199 ns | 1.5e+03 | 1 | 264 B | 2.6 MB |
| `mixed_10` | HemaWire | 2 µs | 1.96 µs to 3.01 µs | 2.09 µs | 121 | 63 | 5.7 kB | 2.7 MB |
| `mixed_1000` | std | 26.3 µs | 25.6 µs to 39.1 µs | 36.7 µs | 879 | 1 | 23.1 kB | 3.0 MB |
| `mixed_1000` | HemaWire | 181 µs | 177 µs to 310 µs | 221 µs | 127 | 5605 | 528.2 kB | 3.0 MB |
| `mixed_10000` | std | 493 µs | 483 µs to 503 µs | 581 µs | 467 | 1 | 230.1 kB | 5.7 MB |
| `mixed_10000` | HemaWire | 2.16 ms | 2 ms to 2.31 ms | 2.71 ms | 107 | 55997 | 5.3 MB | 5.7 MB |
| `nested_10` | std | 1.65 µs | 1.6 µs to 1.71 µs | 1.85 µs | 774 | 1 | 1.3 kB | 2.7 MB |
| `nested_10` | HemaWire | 12.2 µs | 12 µs to 18.3 µs | 15.6 µs | 104 | 341 | 34.5 kB | 2.7 MB |
| `nested_1000` | std | 311 µs | 302 µs to 319 µs | 379 µs | 528 | 1 | 164.3 kB | 4.3 MB |
| `nested_1000` | HemaWire | 1.6 ms | 1.55 ms to 2.52 ms | 1.97 ms | 103 | 40881 | 4.2 MB | 4.3 MB |
| `nested_10000` | std | 3.76 ms | 3.66 ms to 4.98 ms | 4.46 ms | 439 | 1 | 1.6 MB | 18.7 MB |
| `nested_10000` | HemaWire | 17 ms | 16.6 ms to 25.4 ms | 21.5 ms | 97 | 410391 | 42.2 MB | 18.7 MB |

## JSON text to structs

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 35 ns | 34 ns to 36 ns | 41 ns | 1.8e+03 | 0 | 0 B | 2.7 MB |
| `small` | Sera | 203 ns | 201 ns to 351 ns | 293 ns | 310 | 2 | 1.0 kB | 2.7 MB |
| `small` | HemaWire | 911 ns | 872 ns to 1.29 µs | 1.21 µs | 69.1 | 18 | 2.5 kB | 2.7 MB |
| `uniform_10` | std | 415 ns | 408 ns to 422 ns | 529 ns | 1.48e+03 | 3 | 1.4 kB | 2.8 MB |
| `uniform_10` | Sera | 1.64 µs | 1.59 µs to 2.68 µs | 1.81 µs | 376 | 10 | 8.7 kB | 2.8 MB |
| `uniform_10` | HemaWire | 13.3 µs | 11.3 µs to 16.7 µs | 15.6 µs | 46.4 | 302 | 30.8 kB | 2.8 MB |
| `uniform_1000` | std | 39.5 µs | 39.4 µs to 56 µs | 48.7 µs | 1.54e+03 | 9 | 82.8 kB | 3.3 MB |
| `uniform_1000` | Sera | 131 µs | 129 µs to 221 µs | 201 µs | 464 | 24 | 662.5 kB | 3.5 MB |
| `uniform_1000` | HemaWire | 1.07 ms | 1.07 ms to 1.63 ms | 1.17 ms | 56.8 | 29025 | 2.8 MB | 3.3 MB |
| `uniform_10000` | std | 547 µs | 541 µs to 649 µs | 635 µs | 1.12e+03 | 13 | 1.3 MB | 8.6 MB |
| `uniform_10000` | Sera | 1.63 ms | 1.56 ms to 2.11 ms | 1.92 ms | 375 | 35 | 11.3 MB | 10.0 MB |
| `uniform_10000` | HemaWire | 11.8 ms | 11.1 ms to 13.7 ms | 17.3 ms | 51.7 | 290032 | 28.7 MB | 9.0 MB |
| `nested_10` | std | 1.06 µs | 1.04 µs to 1.55 µs | 1.29 µs | 1.2e+03 | 13 | 3.8 kB | 2.8 MB |
| `nested_10` | Sera | 4.62 µs | 4.53 µs to 4.92 µs | 5.45 µs | 276 | 24 | 19.6 kB | 2.8 MB |
| `nested_10` | HemaWire | 37.2 µs | 33.4 µs to 56.2 µs | 49.4 µs | 34.3 | 881 | 98.3 kB | 2.8 MB |
| `nested_1000` | std | 217 µs | 207 µs to 352 µs | 307 µs | 755 | 1009 | 330.9 kB | 4.4 MB |
| `nested_1000` | Sera | 681 µs | 630 µs to 1.1 ms | 790 µs | 241 | 1027 | 2.8 MB | 5.1 MB |
| `nested_1000` | HemaWire | 4.73 ms | 4.57 ms to 7.02 ms | 4.91 ms | 34.8 | 103726 | 11.5 MB | 5.4 MB |
| `nested_10000` | std | 2.41 ms | 2.31 ms to 3.69 ms | 2.57 ms | 685 | 10013 | 4.1 MB | 19.5 MB |
| `nested_10000` | Sera | 7.28 ms | 6.76 ms to 9.44 ms | 7.4 ms | 226 | 10037 | 25.4 MB | 26.7 MB |
| `nested_10000` | HemaWire | 60.9 ms | 52.6 ms to 82.6 ms | 83.4 ms | 27.1 | 1041008 | 116.4 MB | 28.0 MB |

## Structs to JSON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 41 ns | 40 ns to 79 ns | 80 ns | 1.52e+03 | 1 | 72 B | 2.7 MB |
| `small` | Sera | 163 ns | 159 ns to 167 ns | 178 ns | 386 | 6 | 744 B | 2.8 MB |
| `small` | HemaWire | 473 ns | 454 ns to 476 ns | 600 ns | 133 | 16 | 2.0 kB | 2.7 MB |
| `uniform_10` | std | 587 ns | 561 ns to 605 ns | 712 ns | 1.05e+03 | 1 | 624 B | 2.7 MB |
| `uniform_10` | Sera | 1.3 µs | 1.26 µs to 1.79 µs | 1.37 µs | 475 | 9 | 9.7 kB | 2.8 MB |
| `uniform_10` | HemaWire | 7.08 µs | 6.86 µs to 10.2 µs | 10.7 µs | 87 | 234 | 25.6 kB | 2.8 MB |
| `uniform_1000` | std | 59.3 µs | 58.5 µs to 99.2 µs | 71.3 µs | 1.03e+03 | 1 | 60.9 kB | 3.2 MB |
| `uniform_1000` | Sera | 138 µs | 131 µs to 163 µs | 166 µs | 440 | 16 | 757.9 kB | 3.5 MB |
| `uniform_1000` | HemaWire | 696 µs | 686 µs to 740 µs | 782 µs | 87.5 | 23010 | 2.5 MB | 3.4 MB |
| `uniform_10000` | std | 772 µs | 710 µs to 1.21 ms | 1.1 ms | 790 | 1 | 610.0 kB | 8.6 MB |
| `uniform_10000` | Sera | 1.71 ms | 1.66 ms to 2.18 ms | 2.07 ms | 356 | 20 | 11.1 MB | 10.0 MB |
| `uniform_10000` | HemaWire | 8.03 ms | 7.47 ms to 12.6 ms | 10.7 ms | 76 | 230014 | 25.6 MB | 9.4 MB |
| `nested_10` | std | 1.37 µs | 1.32 µs to 1.9 µs | 1.58 µs | 932 | 1 | 1.3 kB | 2.8 MB |
| `nested_10` | Sera | 3.51 µs | 3.41 µs to 3.65 µs | 4.11 µs | 364 | 10 | 20.0 kB | 2.8 MB |
| `nested_10` | HemaWire | 22.4 µs | 22.1 µs to 31.5 µs | 32 µs | 56.9 | 717 | 84.8 kB | 2.8 MB |
| `nested_1000` | std | 219 µs | 215 µs to 344 µs | 244 µs | 750 | 1 | 164.3 kB | 4.4 MB |
| `nested_1000` | Sera | 510 µs | 496 µs to 579 µs | 610 µs | 322 | 17 | 2.6 MB | 5.2 MB |
| `nested_1000` | HemaWire | 3.17 ms | 3.13 ms to 4.69 ms | 3.39 ms | 51.9 | 85758 | 10.3 MB | 5.2 MB |
| `nested_10000` | std | 2.59 ms | 2.53 ms to 2.71 ms | 2.86 ms | 638 | 1 | 1.6 MB | 19.6 MB |
| `nested_10000` | Sera | 5.74 ms | 5.63 ms to 7.34 ms | 6.06 ms | 288 | 20 | 20.9 MB | 26.7 MB |
| `nested_10000` | HemaWire | 36.3 ms | 35.7 ms to 53.1 ms | 42 ms | 45.4 | 860833 | 103.6 MB | 27.0 MB |

## `std.json.Value` to TOON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | toon-blood | 640 ns | 514 ns to 715 ns | 683 ns | 90.7 | 10 | 3.1 kB | 2.7 MB |
| `small` | HemaWire | 1.16 µs | 1.05 µs to 1.39 µs | 1.56 µs | 49.8 | 21 | 4.3 kB | 2.7 MB |
| `uniform_10` | toon-blood | 3.43 µs | 3.39 µs to 5.38 µs | 3.76 µs | 97.8 | 61 | 30.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 12.1 µs | 11.3 µs to 17.1 µs | 17.5 µs | 27.8 | 251 | 46.1 kB | 2.8 MB |
| `uniform_1000` | toon-blood | 559 µs | 513 µs to 1.14 ms | 926 µs | 54.1 | 5024 | 3.0 MB | 6.0 MB |
| `uniform_1000` | HemaWire | 1.36 ms | 1.31 ms to 1.58 ms | 1.83 ms | 22.3 | 24024 | 4.6 MB | 6.1 MB |
| `uniform_10000` | toon-blood | 9.64 ms | 8.52 ms to 11.2 ms | 12.3 ms | 31.4 | 50032 | 32.1 MB | 36.4 MB |
| `uniform_10000` | HemaWire | 20.6 ms | 17.2 ms to 28.4 ms | 29.8 ms | 14.7 | 240032 | 48.0 MB | 36.5 MB |
| `mixed_10` | toon-blood | 1.9 µs | 1.86 µs to 2.03 µs | 2 µs | 157 | 32 | 16.1 kB | 2.7 MB |
| `mixed_10` | HemaWire | 6.76 µs | 6.52 µs to 9.63 µs | 8.75 µs | 43.9 | 136 | 24.8 kB | 2.8 MB |
| `mixed_1000` | toon-blood | 246 µs | 235 µs to 381 µs | 364 µs | 114 | 2172 | 1.5 MB | 4.3 MB |
| `mixed_1000` | HemaWire | 659 µs | 633 µs to 987 µs | 811 µs | 42.5 | 11380 | 2.3 MB | 4.4 MB |
| `mixed_10000` | toon-blood | 3.9 ms | 3.33 ms to 6.49 ms | 4.54 ms | 71.5 | 21520 | 17.6 MB | 19.9 MB |
| `mixed_10000` | HemaWire | 8.18 ms | 7.53 ms to 13.7 ms | 13.6 ms | 34.1 | 113512 | 25.5 MB | 20.0 MB |
| `nested_10` | toon-blood | 14 µs | 13.5 µs to 18.9 µs | 22.5 µs | 95.9 | 198 | 104.4 kB | 2.8 MB |
| `nested_10` | HemaWire | 37.7 µs | 34.8 µs to 55.9 µs | 54.9 µs | 35.6 | 713 | 152.3 kB | 2.8 MB |
| `nested_1000` | toon-blood | 3.43 ms | 3.22 ms to 6.26 ms | 4.88 ms | 45.4 | 21967 | 12.4 MB | 16.0 MB |
| `nested_1000` | HemaWire | 6.81 ms | 6.48 ms to 10.4 ms | 8.2 ms | 22.8 | 83787 | 18.3 MB | 16.0 MB |
| `nested_10000` | toon-blood | 67.6 ms | 63.8 ms to 102 ms | 90 ms | 23 | 220229 | 124.9 MB | 136.0 MB |
| `nested_10000` | HemaWire | 95.2 ms | 91.5 ms to 103 ms | 102 ms | 16.4 | 840814 | 183.6 MB | 136.0 MB |

## TOON writer alone, on its own tree built beforehand (less work than the table above)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | toon-blood | 218 ns | 209 ns to 222 ns | 230 ns | 266 | 5 | 504 B | 2.7 MB |
| `uniform_10` | toon-blood | 1.2 µs | 1.19 µs to 1.22 µs | 1.31 µs | 278 | 9 | 1.9 kB | 2.7 MB |
| `uniform_1000` | toon-blood | 125 µs | 120 µs to 187 µs | 189 µs | 241 | 15 | 98.8 kB | 5.9 MB |
| `uniform_10000` | toon-blood | 2.57 ms | 2.52 ms to 2.66 ms | 3.29 ms | 118 | 19 | 1.6 MB | 35.7 MB |
| `mixed_10` | toon-blood | 856 ns | 825 ns to 1.24 µs | 935 ns | 347 | 8 | 1.8 kB | 2.7 MB |
| `mixed_1000` | toon-blood | 70.6 µs | 69.7 µs to 92.3 µs | 91.3 µs | 397 | 15 | 98.8 kB | 4.3 MB |
| `mixed_10000` | toon-blood | 1.04 ms | 926 µs to 1.29 ms | 1.3 ms | 269 | 19 | 1.6 MB | 19.0 MB |
| `nested_10` | toon-blood | 7.77 µs | 5.33 µs to 8.7 µs | 8.34 µs | 173 | 21 | 8.2 kB | 2.8 MB |
| `nested_1000` | toon-blood | 1.12 ms | 952 µs to 1.39 ms | 1.41 ms | 139 | 1018 | 987.1 kB | 15.9 MB |
| `nested_10000` | toon-blood | 18.4 ms | 16.7 ms to 25.4 ms | 22.6 ms | 84.8 | 10021 | 8.3 MB | 135.0 MB |

## TOON text to `std.json.Value` (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 1.76 µs | 1.22 µs to 1.98 µs | 1.84 µs | 32.9 | 25 | 3.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 9.48 µs | 7.3 µs to 10.9 µs | 10.1 µs | 35.3 | 109 | 23.7 kB | 2.8 MB |
| `uniform_1000` | HemaWire | 731 µs | 693 µs to 1.04 ms | 839 µs | 41.4 | 6462 | 1.5 MB | 6.1 MB |
| `uniform_10000` | HemaWire | 8.86 ms | 7.93 ms to 9.49 ms | 11.1 ms | 34.2 | 64311 | 19.5 MB | 36.7 MB |
| `mixed_10` | HemaWire | 7.1 µs | 6.53 µs to 9.29 µs | 8.58 µs | 41.9 | 92 | 22.5 kB | 2.8 MB |
| `mixed_1000` | HemaWire | 589 µs | 575 µs to 812 µs | 645 µs | 47.6 | 6043 | 1.7 MB | 4.4 MB |
| `mixed_10000` | HemaWire | 6.58 ms | 6.48 ms to 10.3 ms | 8.64 ms | 42.4 | 59999 | 15.0 MB | 19.5 MB |
| `nested_10` | HemaWire | 34.1 µs | 32.9 µs to 51.9 µs | 48.7 µs | 39.4 | 520 | 109.1 kB | 2.9 MB |
| `nested_1000` | HemaWire | 6.7 ms | 4.49 ms to 7.06 ms | 6.85 ms | 23.2 | 53766 | 10.6 MB | 15.9 MB |
| `nested_10000` | HemaWire | 61.5 ms | 56.2 ms to 69.3 ms | 74.5 ms | 25.3 | 538088 | 111.9 MB | 134.4 MB |

## TOON text to structs (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 1.57 µs | 1.49 µs to 1.73 µs | 1.71 µs | 37 | 29 | 3.7 kB | 2.8 MB |
| `uniform_10` | HemaWire | 11.7 µs | 11.3 µs to 16.8 µs | 13.2 µs | 28.7 | 192 | 31.2 kB | 2.8 MB |
| `uniform_1000` | HemaWire | 1.12 ms | 1.06 ms to 1.54 ms | 1.31 ms | 27 | 14471 | 2.2 MB | 6.1 MB |
| `uniform_10000` | HemaWire | 11.7 ms | 11.6 ms to 13.7 ms | 12.1 ms | 26 | 144324 | 26.9 MB | 36.8 MB |
| `nested_10` | HemaWire | 46.2 µs | 46 µs to 48.4 µs | 58 µs | 29.1 | 797 | 137.9 kB | 2.9 MB |
| `nested_1000` | HemaWire | 6.07 ms | 5.91 ms to 9.14 ms | 7.47 ms | 25.6 | 86679 | 14.1 MB | 16.0 MB |
| `nested_10000` | HemaWire | 83.4 ms | 81.9 ms to 141 ms | 131 ms | 18.7 | 868413 | 147.7 MB | 134.4 MB |

## Structs to TOON text (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 1.27 µs | 1.19 µs to 1.29 µs | 1.38 µs | 45.7 | 28 | 5.3 kB | 2.8 MB |
| `uniform_10` | HemaWire | 14.2 µs | 14.1 µs to 14.3 µs | 17.8 µs | 23.5 | 364 | 60.4 kB | 2.8 MB |
| `uniform_1000` | HemaWire | 1.73 ms | 1.67 ms to 2.7 ms | 2.24 ms | 17.5 | 35033 | 5.9 MB | 6.2 MB |
| `uniform_10000` | HemaWire | 23 ms | 22.7 ms to 24.1 ms | 27 ms | 13.2 | 350045 | 62.3 MB | 37.5 MB |
| `nested_10` | HemaWire | 45.8 µs | 45.3 µs to 71 µs | 60.2 µs | 29.3 | 1089 | 202.6 kB | 2.9 MB |
| `nested_1000` | HemaWire | 8.28 ms | 7.87 ms to 9.07 ms | 11.1 ms | 18.8 | 128664 | 24.3 MB | 16.3 MB |
| `nested_10000` | HemaWire | 116 ms | 113 ms to 180 ms | 185 ms | 13.4 | 1291256 | 245.0 MB | 139.5 MB |

## Steps of the typed HemaWire calls on `nested_10000`, each timed alone

| Step | Median | Lowest to highest |
| --- | ---: | ---: |
| `hemawire.check_tree` on the tree | 13 ms | 12.6 ms to 14 ms |
| `from_value`: the tree into structs | 16.4 ms | 16.2 ms to 20 ms |
| `to_value`: structs into a tree | 19 ms | 17.3 ms to 33 ms |
| Building the field paths of one successful read, and nothing else | 6.25 ms | 6.1 ms to 10.2 ms |

## Release build of one struct read and written once

| Program | Cache | Median s | Lowest to highest | Peak compiler RSS | Binary |
| --- | --- | ---: | ---: | ---: | ---: |
| `empty` | cold | 0.32 | 0.32 to 0.34 | 126.5 MB | 96.5 kB |
| `empty` | warm | 0.02 | 0.01 to 0.02 | 27.3 MB | 96.5 kB |
| `std_json` | cold | 0.55 | 0.50 to 0.57 | 198.7 MB | 180.1 kB |
| `std_json` | warm | 0.01 | 0.01 to 0.02 | 27.3 MB | 180.1 kB |
| `hemawire_json` | cold | 0.94 | 0.93 to 2.19 | 231.5 MB | 400.8 kB |
| `hemawire_json` | warm | 0.02 | 0.01 to 0.02 | 27.5 MB | 400.8 kB |
| `hemawire_toon` | cold | 1.02 | 0.98 to 2.31 | 215.4 MB | 335.6 kB |
| `hemawire_toon` | warm | 0.02 | 0.01 to 0.02 | 27.5 MB | 335.6 kB |
| `sera_json` | cold | 0.99 | 0.96 to 1.04 | 224.5 MB | 345.8 kB |
| `sera_json` | warm | 0.02 | 0.02 to 0.02 | 27.7 MB | 345.8 kB |
