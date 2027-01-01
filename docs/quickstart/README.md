# Quickstart: one model, one table, one type error

[Português](README.pt-BR.md)

A small application of your own that reads orders from JSON, writes them as a TOON table and reports a wrong field.
You do not need to know how the HemaWire repository is organized.

## What was tested

| Install form | Status |
| --- | --- |
| Git dependency pinned to a commit, `rev: "a8800a2ccfa6736b47ed3d3ccf07081bb09fc71828418b108ba7c6e13b926695"` | Tested from a new directory on Linux x86-64 |
| Git tag or package registry | Not available, there is no release yet |
| `branch: "main"` or a local `.Path` dependency for the adapters | Not tested here |

Tested with Blood 0.0.30 and Clang 18.1.3. Other systems are untested.

## 1. Requirements

[Blood 0.0.30](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started), Clang 16 or later, Git and
access to GitHub.

## 2. Create the application

In an empty directory, create these three files. They are copies of
[examples/consumer/json-and-toon](../../examples/consumer/json-and-toon).

`package.blood`

```blood
// A separate application that installs HemaWire from Git. `hemawire` and each adapter come from the same revision.
Package {
    name: "shop"
    toolchain: "0.0.30"
    entry: "shop.main"
    caps: [.Stdio]
    deps: [
        Dep {
            name: "hemawire"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "a8800a2ccfa6736b47ed3d3ccf07081bb09fc71828418b108ba7c6e13b926695"
                path: "core"
            }
        },
        Dep {
            name: "hemawire_json"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "a8800a2ccfa6736b47ed3d3ccf07081bb09fc71828418b108ba7c6e13b926695"
                path: "json"
            }
        },
        Dep {
            name: "hemawire_toon"
            source: .Git {
                url: "https://github.com/whoisclebs/hemawire.git"
                rev: "a8800a2ccfa6736b47ed3d3ccf07081bb09fc71828418b108ba7c6e13b926695"
                path: "toon"
            }
        },
    ]
}
```

`order.blood`, the model

```blood
namespace shop

/// One order. This is the only declaration of the model.
@derive(hemawire.Model)
pub struct Order {
    pub id: u64
    pub customer: str
    pub total_cents: u64
}
```

`main.blood`

```blood
namespace shop

pub fn main() needs { std.sys.Stdio } fails { std.sys.IoError, hemawire.Error } {
    // The first ID is 2^53 + 1, which a reader that goes through `f64` would change.
    let json = r#"[{"id":9007199254740993,"customer":"Ana, Silva","total_cents":1990},{"id":42,"customer":"João","total_cents":3500}]"#
    let orders = hemawire_json.decode<Vec<Order>>(json)?
    let table = hemawire_toon.encode<Vec<Order>>(orders)?
    std.sys.Stdio.write_out("$table\n")?

    // The same table with text where the second order needs a number.
    let wrong = "[2]{id,customer,total_cents}:\n  9007199254740993,\"Ana, Silva\",1990\n  42,João,abc"
    let read: std.Result<Vec<Order>, hemawire.Error> = try hemawire_toon.decode<Vec<Order>>(wrong)
    match read {
        .Ok(_) => std.sys.Stdio.write_out("accepted\n")?,
        .Err(error) => std.sys.Stdio.write_out("${error.report()}\n")?,
    }
}
```

## 3. Run it

```sh
blood pkg lock
blood run shop.main
```

`blood pkg lock` downloads the packages and writes `package.lock`. The program prints this.

```text
[2]{id,customer,total_cents}:
  9007199254740993,"Ana, Silva",1990
  42,João,3500
toon: Type at $[1].total_cents (line 3, column 12): expected u64, found str
```

The first three lines are the table: field names appear once, and `Ana, Silva` is quoted because of its comma. The
last line is the error: the second order (`$[1]`, counting from 0) has `abc` in `total_cents`, at line 3, column 12.
It names the types and never copies the value. Replace `abc` with a number and the program prints `accepted`.

## Only one format

Declare `hemawire` and the adapter you need, both at the same `rev`. The other adapter is not downloaded.

- JSON: [examples/consumer/json-only](../../examples/consumer/json-only). It prints:

  ```text
  [{"id":9007199254740993,"customer":"Ana, Silva","total_cents":1990}]
  json: Type at $[0].total_cents: expected u64, found str
  ```

  An error from the model has no line or column in JSON.
- TOON: [examples/consumer/toon-only](../../examples/consumer/toon-only). It prints:

  ```text
  [1]{id,customer,total_cents}:
    9007199254740993,"Ana, Silva",1990
  toon: Type at $[0].total_cents (line 2, column 12): expected u64, found str
  ```

## Next

[Data rules and diagnostics](../guide/README.md) and [what is tested](../compatibility/README.md).
