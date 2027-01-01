# 60-second demonstration

Shows one model, one TOON table and one type error, using
[examples/consumer/json-and-toon](../../examples/consumer/json-and-toon).

## Before recording

Download and compile once, so that the network and the first build are not on screen. Run from the repository root.

```sh
demo=$(mktemp -d)
cp examples/consumer/json-and-toon/*.blood "$demo"
cd "$demo"
blood pkg lock
blood run shop.main
```

## Script

| Time | On screen | Say |
| --- | --- | --- |
| 0:00-0:10 | `cat order.blood` | "This is the only model. One derive line, three fields, and a 64-bit ID." |
| 0:10-0:20 | `cat package.blood` | "The core and the two formats install from Git, pinned to one commit." |
| 0:20-0:35 | `blood run shop.main`, point at the table | "Two JSON orders become a TOON table. The ID ends in 993, the first integer a double cannot hold, and every digit is there." |
| 0:35-0:50 | point at the last line | "One order had text where a number belongs. The error gives the field, the line and the column, without printing the value." |
| 0:50-1:00 | `cat package.lock` | "The lock file records the exact commit. Need only JSON? Declare only the JSON adapter." |

## Real output

From `blood run shop.main`, Blood 0.0.30 on Linux x86-64, HemaWire at
`a8800a2ccfa6736b47ed3d3ccf07081bb09fc71828418b108ba7c6e13b926695`.

```text
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,3500
toon: Type at $[1].total_cents (line 3, column 12): expected u64, found str
```

HemaWire has no release yet. Do not present it as stable, and do not claim more targets or conformance than
[the compatibility page](../compatibility/README.md) lists.
