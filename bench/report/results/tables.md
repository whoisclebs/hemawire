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
| `small` | std | 90 ns | 89 ns to 92 ns | 94 ns | 702 | 2 | 368 B | 2.7 MB |
| `small` | HemaWire | 132 ns | 130 ns to 202 ns | 138 ns | 477 | 2 | 368 B | 2.8 MB |
| `uniform_10` | std | 1.18 µs | 1.17 µs to 1.47 µs | 1.2 µs | 523 | 23 | 5.0 kB | 2.7 MB |
| `uniform_10` | HemaWire | 1.39 µs | 1.37 µs to 1.57 µs | 1.45 µs | 442 | 23 | 5.0 kB | 2.8 MB |
| `uniform_1000` | std | 174 µs | 172 µs to 299 µs | 185 µs | 350 | 2003 | 364.3 kB | 3.3 MB |
| `uniform_1000` | HemaWire | 186 µs | 182 µs to 282 µs | 193 µs | 327 | 2003 | 364.3 kB | 3.3 MB |
| `uniform_10000` | std | 2.03 ms | 1.95 ms to 3.08 ms | 2.92 ms | 301 | 20003 | 3.6 MB | 8.9 MB |
| `uniform_10000` | HemaWire | 2.17 ms | 2.12 ms to 3.55 ms | 2.26 ms | 281 | 20003 | 3.6 MB | 9.0 MB |
| `mixed_10` | std | 523 ns | 501 ns to 807 ns | 600 ns | 464 | 13 | 3.8 kB | 2.7 MB |
| `mixed_10` | HemaWire | 659 ns | 640 ns to 750 ns | 693 ns | 369 | 13 | 3.8 kB | 2.8 MB |
| `mixed_1000` | std | 77.5 µs | 75.9 µs to 118 µs | 81.7 µs | 298 | 952 | 285.0 kB | 3.0 MB |
| `mixed_1000` | HemaWire | 87.1 µs | 85.7 µs to 98.4 µs | 99.9 µs | 266 | 952 | 285.0 kB | 3.1 MB |
| `mixed_10000` | std | 1.02 ms | 981 µs to 1.04 ms | 1.04 ms | 225 | 9493 | 3.6 MB | 6.3 MB |
| `mixed_10000` | HemaWire | 1.2 ms | 1.13 ms to 1.26 ms | 1.3 ms | 192 | 9493 | 3.6 MB | 6.3 MB |
| `nested_10` | std | 3.08 µs | 3.06 µs to 5.16 µs | 3.31 µs | 415 | 79 | 16.1 kB | 2.8 MB |
| `nested_10` | HemaWire | 3.56 µs | 3.54 µs to 5.75 µs | 4.7 µs | 358 | 79 | 16.1 kB | 2.8 MB |
| `nested_1000` | std | 823 µs | 795 µs to 1.23 ms | 924 µs | 200 | 8979 | 1.7 MB | 4.9 MB |
| `nested_1000` | HemaWire | 925 µs | 886 µs to 1.48 ms | 1.12 ms | 178 | 8979 | 1.7 MB | 4.9 MB |
| `nested_10000` | std | 10.5 ms | 9.79 ms to 19.1 ms | 11 ms | 157 | 90081 | 17.3 MB | 24.2 MB |
| `nested_10000` | HemaWire | 12 ms | 11.1 ms to 12.4 ms | 12.9 ms | 138 | 90081 | 17.3 MB | 24.2 MB |

## `std.json.Value` to JSON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 43 ns | 42 ns to 43 ns | 44 ns | 1.47e+03 | 1 | 72 B | 2.7 MB |
| `small` | HemaWire | 84 ns | 82 ns to 89 ns | 85 ns | 753 | 1 | 72 B | 2.8 MB |
| `uniform_10` | std | 676 ns | 661 ns to 681 ns | 741 ns | 911 | 1 | 624 B | 2.7 MB |
| `uniform_10` | HemaWire | 1.07 µs | 1.06 µs to 1.91 µs | 1.13 µs | 577 | 1 | 624 B | 2.8 MB |
| `uniform_1000` | std | 71.5 µs | 71 µs to 73 µs | 78.5 µs | 852 | 1 | 60.9 kB | 3.2 MB |
| `uniform_1000` | HemaWire | 114 µs | 113 µs to 174 µs | 168 µs | 537 | 1 | 60.9 kB | 3.2 MB |
| `uniform_10000` | std | 930 µs | 906 µs to 972 µs | 1.03 ms | 656 | 1 | 610.0 kB | 8.0 MB |
| `uniform_10000` | HemaWire | 1.44 ms | 1.36 ms to 1.46 ms | 1.56 ms | 424 | 1 | 610.0 kB | 8.0 MB |
| `mixed_10` | std | 164 ns | 161 ns to 271 ns | 187 ns | 1.48e+03 | 1 | 264 B | 2.7 MB |
| `mixed_10` | HemaWire | 342 ns | 340 ns to 346 ns | 361 ns | 710 | 1 | 264 B | 2.8 MB |
| `mixed_1000` | std | 25.8 µs | 25.6 µs to 26.1 µs | 26.4 µs | 896 | 1 | 23.1 kB | 3.0 MB |
| `mixed_1000` | HemaWire | 45.3 µs | 44.3 µs to 46.3 µs | 47.1 µs | 511 | 1 | 23.1 kB | 3.1 MB |
| `mixed_10000` | std | 472 µs | 465 µs to 578 µs | 509 µs | 488 | 1 | 230.1 kB | 5.7 MB |
| `mixed_10000` | HemaWire | 701 µs | 692 µs to 743 µs | 762 µs | 328 | 1 | 230.1 kB | 5.7 MB |
| `nested_10` | std | 1.61 µs | 1.6 µs to 2.19 µs | 1.7 µs | 793 | 1 | 1.3 kB | 2.7 MB |
| `nested_10` | HemaWire | 2.55 µs | 2.55 µs to 2.57 µs | 2.63 µs | 499 | 1 | 1.3 kB | 2.8 MB |
| `nested_1000` | std | 306 µs | 304 µs to 421 µs | 338 µs | 536 | 1 | 164.3 kB | 4.3 MB |
| `nested_1000` | HemaWire | 446 µs | 442 µs to 629 µs | 646 µs | 368 | 1 | 164.3 kB | 4.4 MB |
| `nested_10000` | std | 3.61 ms | 3.6 ms to 3.89 ms | 3.97 ms | 457 | 1 | 1.6 MB | 18.7 MB |
| `nested_10000` | HemaWire | 5.2 ms | 5.12 ms to 5.59 ms | 5.46 ms | 317 | 1 | 1.6 MB | 18.7 MB |

## JSON text to structs

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 34 ns | 34 ns to 39 ns | 36 ns | 1.83e+03 | 0 | 0 B | 2.7 MB |
| `small` | Sera | 203 ns | 201 ns to 230 ns | 207 ns | 310 | 2 | 1.0 kB | 2.8 MB |
| `small` | HemaWire | 58 ns | 52 ns to 92 ns | 64 ns | 1.09e+03 | 0 | 0 B | 2.8 MB |
| `uniform_10` | std | 427 ns | 420 ns to 758 ns | 460 ns | 1.44e+03 | 3 | 1.4 kB | 2.8 MB |
| `uniform_10` | Sera | 1.59 µs | 1.59 µs to 1.6 µs | 1.76 µs | 387 | 10 | 8.7 kB | 2.8 MB |
| `uniform_10` | HemaWire | 575 ns | 573 ns to 584 ns | 610 ns | 1.07e+03 | 4 | 1.4 kB | 2.8 MB |
| `uniform_1000` | std | 38.7 µs | 38.5 µs to 45.3 µs | 45.3 µs | 1.57e+03 | 9 | 82.8 kB | 3.4 MB |
| `uniform_1000` | Sera | 131 µs | 128 µs to 195 µs | 144 µs | 465 | 24 | 662.5 kB | 3.6 MB |
| `uniform_1000` | HemaWire | 55.5 µs | 55.1 µs to 128 µs | 59.7 µs | 1.1e+03 | 10 | 82.9 kB | 3.3 MB |
| `uniform_10000` | std | 551 µs | 543 µs to 891 µs | 662 µs | 1.11e+03 | 13 | 1.3 MB | 8.6 MB |
| `uniform_10000` | Sera | 1.59 ms | 1.56 ms to 1.81 ms | 1.64 ms | 385 | 35 | 11.3 MB | 10.1 MB |
| `uniform_10000` | HemaWire | 692 µs | 660 µs to 918 µs | 839 µs | 882 | 14 | 1.3 MB | 8.6 MB |
| `nested_10` | std | 1.04 µs | 1.03 µs to 1.77 µs | 1.17 µs | 1.23e+03 | 13 | 3.8 kB | 2.8 MB |
| `nested_10` | Sera | 4.6 µs | 4.56 µs to 7.97 µs | 4.85 µs | 277 | 24 | 19.6 kB | 2.8 MB |
| `nested_10` | HemaWire | 1.37 µs | 1.35 µs to 2.74 µs | 1.55 µs | 932 | 14 | 3.9 kB | 2.8 MB |
| `nested_1000` | std | 212 µs | 210 µs to 251 µs | 229 µs | 774 | 1009 | 330.9 kB | 4.4 MB |
| `nested_1000` | Sera | 662 µs | 628 µs to 1.34 ms | 990 µs | 248 | 1027 | 2.8 MB | 5.2 MB |
| `nested_1000` | HemaWire | 310 µs | 260 µs to 516 µs | 324 µs | 530 | 1010 | 331.0 kB | 4.5 MB |
| `nested_10000` | std | 2.6 ms | 2.36 ms to 5.47 ms | 2.83 ms | 635 | 10013 | 4.1 MB | 19.6 MB |
| `nested_10000` | Sera | 7.65 ms | 6.86 ms to 11.2 ms | 8.76 ms | 216 | 10037 | 25.4 MB | 26.8 MB |
| `nested_10000` | HemaWire | 2.94 ms | 2.88 ms to 3.26 ms | 3.49 ms | 561 | 10014 | 4.1 MB | 19.6 MB |

## Structs to JSON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | std | 42 ns | 40 ns to 66 ns | 45 ns | 1.51e+03 | 1 | 72 B | 2.8 MB |
| `small` | Sera | 161 ns | 159 ns to 183 ns | 196 ns | 392 | 6 | 744 B | 2.8 MB |
| `small` | HemaWire | 41 ns | 40 ns to 86 ns | 43 ns | 1.54e+03 | 1 | 136 B | 2.8 MB |
| `uniform_10` | std | 603 ns | 587 ns to 675 ns | 673 ns | 1.02e+03 | 1 | 624 B | 2.8 MB |
| `uniform_10` | Sera | 1.3 µs | 1.27 µs to 2.31 µs | 1.34 µs | 473 | 9 | 9.7 kB | 2.8 MB |
| `uniform_10` | HemaWire | 642 ns | 404 ns to 819 ns | 714 ns | 960 | 5 | 2.0 kB | 2.8 MB |
| `uniform_1000` | std | 61.9 µs | 60.2 µs to 88.6 µs | 67.6 µs | 985 | 1 | 60.9 kB | 3.3 MB |
| `uniform_1000` | Sera | 132 µs | 128 µs to 155 µs | 137 µs | 460 | 16 | 757.9 kB | 3.5 MB |
| `uniform_1000` | HemaWire | 35 µs | 31.9 µs to 62.5 µs | 39.3 µs | 1.74e+03 | 11 | 131.1 kB | 3.3 MB |
| `uniform_10000` | std | 750 µs | 704 µs to 808 µs | 796 µs | 813 | 1 | 610.0 kB | 8.6 MB |
| `uniform_10000` | Sera | 1.69 ms | 1.62 ms to 1.91 ms | 1.77 ms | 360 | 20 | 11.1 MB | 10.1 MB |
| `uniform_10000` | HemaWire | 464 µs | 456 µs to 539 µs | 583 µs | 1.32e+03 | 15 | 2.1 MB | 8.6 MB |
| `nested_10` | std | 1.35 µs | 1.33 µs to 2.48 µs | 1.66 µs | 942 | 1 | 1.3 kB | 2.8 MB |
| `nested_10` | Sera | 4.04 µs | 3.46 µs to 4.38 µs | 4.19 µs | 316 | 10 | 20.0 kB | 2.8 MB |
| `nested_10` | HemaWire | 828 ns | 824 ns to 936 ns | 915 ns | 1.54e+03 | 6 | 4.1 kB | 2.8 MB |
| `nested_1000` | std | 221 µs | 217 µs to 394 µs | 226 µs | 744 | 1 | 164.3 kB | 4.4 MB |
| `nested_1000` | Sera | 496 µs | 485 µs to 850 µs | 607 µs | 331 | 17 | 2.6 MB | 5.2 MB |
| `nested_1000` | HemaWire | 113 µs | 108 µs to 128 µs | 125 µs | 1.45e+03 | 13 | 524.3 kB | 4.4 MB |
| `nested_10000` | std | 2.65 ms | 2.6 ms to 3.7 ms | 2.79 ms | 622 | 1 | 1.6 MB | 19.6 MB |
| `nested_10000` | Sera | 6.49 ms | 5.61 ms to 8.01 ms | 6.91 ms | 254 | 20 | 20.9 MB | 26.8 MB |
| `nested_10000` | HemaWire | 1.48 ms | 1.44 ms to 1.66 ms | 1.68 ms | 1.11e+03 | 16 | 4.2 MB | 19.6 MB |

## `std.json.Value` to TOON text

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | toon-blood | 426 ns | 421 ns to 438 ns | 446 ns | 136 | 10 | 3.1 kB | 2.7 MB |
| `small` | HemaWire | 586 ns | 583 ns to 602 ns | 614 ns | 98.9 | 13 | 3.4 kB | 2.8 MB |
| `uniform_10` | toon-blood | 3.39 µs | 3.31 µs to 5.55 µs | 3.54 µs | 98.8 | 61 | 30.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 5.8 µs | 5.77 µs to 5.9 µs | 6.14 µs | 57.8 | 131 | 35.4 kB | 2.8 MB |
| `uniform_1000` | toon-blood | 524 µs | 503 µs to 826 µs | 596 µs | 57.8 | 5024 | 3.0 MB | 6.1 MB |
| `uniform_1000` | HemaWire | 790 µs | 751 µs to 1.25 ms | 853 µs | 38.3 | 12024 | 3.5 MB | 6.1 MB |
| `uniform_10000` | toon-blood | 9.28 ms | 9.02 ms to 13.3 ms | 11.3 ms | 32.7 | 50032 | 32.1 MB | 36.5 MB |
| `uniform_10000` | HemaWire | 12.1 ms | 11.8 ms to 14.1 ms | 14.7 ms | 25.1 | 120032 | 37.2 MB | 36.5 MB |
| `mixed_10` | toon-blood | 1.92 µs | 1.9 µs to 2.24 µs | 1.95 µs | 155 | 32 | 16.1 kB | 2.8 MB |
| `mixed_10` | HemaWire | 3.38 µs | 3.29 µs to 5.83 µs | 3.59 µs | 87.8 | 74 | 19.3 kB | 2.8 MB |
| `mixed_1000` | toon-blood | 234 µs | 230 µs to 271 µs | 275 µs | 120 | 2172 | 1.5 MB | 4.4 MB |
| `mixed_1000` | HemaWire | 363 µs | 357 µs to 638 µs | 401 µs | 77.2 | 5776 | 1.8 MB | 4.4 MB |
| `mixed_10000` | toon-blood | 3.7 ms | 3.38 ms to 4.19 ms | 4.04 ms | 75.4 | 21520 | 17.6 MB | 20.0 MB |
| `mixed_10000` | HemaWire | 5.24 ms | 4.87 ms to 6.52 ms | 5.95 ms | 53.3 | 57516 | 20.4 MB | 20.1 MB |
| `nested_10` | toon-blood | 13.2 µs | 13 µs to 13.2 µs | 14.7 µs | 102 | 198 | 104.4 kB | 2.9 MB |
| `nested_10` | HemaWire | 20.2 µs | 20.1 µs to 41.4 µs | 24.9 µs | 66.5 | 373 | 119.1 kB | 2.9 MB |
| `nested_1000` | toon-blood | 3.53 ms | 3.24 ms to 3.63 ms | 4.08 ms | 44 | 21967 | 12.4 MB | 16.0 MB |
| `nested_1000` | HemaWire | 4.3 ms | 4.14 ms to 6.14 ms | 5.6 ms | 36.2 | 42907 | 14.2 MB | 16.0 MB |
| `nested_10000` | toon-blood | 66.3 ms | 62.8 ms to 105 ms | 84.1 ms | 23.5 | 220229 | 124.9 MB | 136.0 MB |
| `nested_10000` | HemaWire | 75.2 ms | 72.6 ms to 145 ms | 78.8 ms | 20.7 | 430424 | 143.0 MB | 136.0 MB |

## TOON writer alone, on its own tree built beforehand (less work than the table above)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | toon-blood | 222 ns | 216 ns to 355 ns | 237 ns | 262 | 5 | 504 B | 2.7 MB |
| `uniform_10` | toon-blood | 1.21 µs | 1.19 µs to 1.96 µs | 1.25 µs | 277 | 9 | 1.9 kB | 2.8 MB |
| `uniform_1000` | toon-blood | 125 µs | 120 µs to 301 µs | 144 µs | 243 | 15 | 98.8 kB | 6.0 MB |
| `uniform_10000` | toon-blood | 2.66 ms | 2.26 ms to 2.84 ms | 2.89 ms | 114 | 19 | 1.6 MB | 35.8 MB |
| `mixed_10` | toon-blood | 844 ns | 841 ns to 860 ns | 905 ns | 352 | 8 | 1.8 kB | 2.7 MB |
| `mixed_1000` | toon-blood | 70.4 µs | 68.8 µs to 71.6 µs | 72.1 µs | 398 | 15 | 98.8 kB | 4.3 MB |
| `mixed_10000` | toon-blood | 966 µs | 961 µs to 1.29 ms | 990 µs | 289 | 19 | 1.6 MB | 19.0 MB |
| `nested_10` | toon-blood | 5.43 µs | 5.33 µs to 5.56 µs | 5.69 µs | 247 | 21 | 8.2 kB | 2.8 MB |
| `nested_1000` | toon-blood | 1.07 ms | 945 µs to 1.36 ms | 1.11 ms | 145 | 1018 | 987.1 kB | 15.9 MB |
| `nested_10000` | toon-blood | 17.4 ms | 16.9 ms to 17.8 ms | 18.5 ms | 89.6 | 10021 | 8.3 MB | 135.1 MB |

## TOON text to `std.json.Value` (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 1.31 µs | 1.21 µs to 1.83 µs | 1.65 µs | 44.4 | 25 | 3.3 kB | 2.7 MB |
| `uniform_10` | HemaWire | 7.21 µs | 7.05 µs to 8.83 µs | 7.85 µs | 46.5 | 109 | 23.7 kB | 2.8 MB |
| `uniform_1000` | HemaWire | 727 µs | 703 µs to 1.26 ms | 755 µs | 41.6 | 6462 | 1.5 MB | 6.1 MB |
| `uniform_10000` | HemaWire | 8.68 ms | 8.21 ms to 10.2 ms | 9.59 ms | 34.9 | 64311 | 19.5 MB | 36.8 MB |
| `mixed_10` | HemaWire | 6.44 µs | 6.22 µs to 9.94 µs | 7.33 µs | 46.2 | 92 | 22.5 kB | 2.8 MB |
| `mixed_1000` | HemaWire | 599 µs | 575 µs to 693 µs | 661 µs | 46.8 | 6043 | 1.7 MB | 4.4 MB |
| `mixed_10000` | HemaWire | 6.42 ms | 6.34 ms to 7.81 ms | 6.97 ms | 43.4 | 59999 | 15.0 MB | 19.5 MB |
| `nested_10` | HemaWire | 32.4 µs | 32.2 µs to 40.5 µs | 36 µs | 41.4 | 520 | 109.1 kB | 2.9 MB |
| `nested_1000` | HemaWire | 4.6 ms | 4.37 ms to 9.62 ms | 5.15 ms | 33.8 | 53766 | 10.6 MB | 15.9 MB |
| `nested_10000` | HemaWire | 61.2 ms | 56.4 ms to 79.1 ms | 73.4 ms | 25.5 | 538088 | 111.9 MB | 134.5 MB |

## TOON text to structs (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 1.32 µs | 1.29 µs to 1.35 µs | 1.55 µs | 43.9 | 26 | 3.4 kB | 2.8 MB |
| `uniform_10` | HemaWire | 8.45 µs | 8.41 µs to 10.6 µs | 9.11 µs | 39.6 | 131 | 25.6 kB | 2.9 MB |
| `uniform_1000` | HemaWire | 804 µs | 789 µs to 1.32 ms | 843 µs | 37.6 | 8464 | 1.7 MB | 6.2 MB |
| `uniform_10000` | HemaWire | 9.45 ms | 9.26 ms to 11.7 ms | 10.4 ms | 32.1 | 84313 | 21.2 MB | 36.9 MB |
| `nested_10` | HemaWire | 36 µs | 35.4 µs to 39.7 µs | 39.1 µs | 37.4 | 605 | 116.8 kB | 3.0 MB |
| `nested_1000` | HemaWire | 4.93 ms | 4.89 ms to 7.11 ms | 5.52 ms | 31.5 | 62756 | 11.4 MB | 16.0 MB |
| `nested_10000` | HemaWire | 68.5 ms | 66.4 ms to 77.2 ms | 82.6 ms | 22.7 | 628129 | 120.4 MB | 134.5 MB |

## Structs to TOON text (no equivalent to compare with)

| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `small` | HemaWire | 696 ns | 684 ns to 752 ns | 742 ns | 83.3 | 16 | 3.9 kB | 2.8 MB |
| `uniform_10` | HemaWire | 7.29 µs | 7.02 µs to 8.82 µs | 9.22 µs | 46 | 175 | 42.4 kB | 2.9 MB |
| `uniform_1000` | HemaWire | 982 µs | 953 µs to 1.14 ms | 1.04 ms | 30.8 | 16034 | 4.1 MB | 6.3 MB |
| `uniform_10000` | HemaWire | 14.1 ms | 12 ms to 16.8 ms | 16.3 ms | 21.5 | 160046 | 44.1 MB | 38.0 MB |
| `nested_10` | HemaWire | 24.9 µs | 24.5 µs to 37.2 µs | 33 µs | 53.9 | 526 | 141.9 kB | 3.0 MB |
| `nested_1000` | HemaWire | 5.79 ms | 5.21 ms to 6.3 ms | 6.5 ms | 26.9 | 59881 | 16.8 MB | 16.8 MB |
| `nested_10000` | HemaWire | 94.7 ms | 86.1 ms to 97.7 ms | 97 ms | 16.5 | 600555 | 169.0 MB | 142.7 MB |

## Steps of the tree path on `nested_10000`, each timed alone (a successful typed call no longer takes it)

| Step | Median | Lowest to highest |
| --- | ---: | ---: |
| `hemawire.check_tree` on the tree | 1.61 ms | 1.54 ms to 2.32 ms |
| `from_value`: the tree into structs | 4.11 ms | 3.91 ms to 17.5 ms |
| `to_value`: structs into a tree | 10.7 ms | 9.91 ms to 16.1 ms |
| Building the field paths of one successful read, and nothing else | 6.2 ms | 6.1 ms to 11.1 ms |

## Release build of one struct read and written once

| Program | Cache | Median s | Lowest to highest | Peak compiler RSS | Binary |
| --- | --- | ---: | ---: | ---: | ---: |
| `empty` | cold | 0.28 | 0.27 to 0.29 | 126.5 MB | 96.5 kB |
| `empty` | warm | 0.01 | 0.01 to 0.01 | 27.4 MB | 96.5 kB |
| `std_json` | cold | 0.45 | 0.45 to 0.45 | 200.0 MB | 180.1 kB |
| `std_json` | warm | 0.01 | 0.01 to 0.02 | 27.3 MB | 180.1 kB |
| `hemawire_json` | cold | 0.93 | 0.92 to 1.87 | 233.0 MB | 402.5 kB |
| `hemawire_json` | warm | 0.01 | 0.01 to 0.02 | 27.5 MB | 402.5 kB |
| `hemawire_toon` | cold | 0.99 | 0.94 to 2.09 | 224.6 MB | 333.6 kB |
| `hemawire_toon` | warm | 0.01 | 0.01 to 0.01 | 27.9 MB | 333.6 kB |
| `sera_json` | cold | 0.83 | 0.82 to 0.87 | 225.8 MB | 345.8 kB |
| `sera_json` | warm | 0.01 | 0.01 to 0.01 | 28.2 MB | 345.8 kB |
