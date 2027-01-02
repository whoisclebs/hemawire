"""Turns the raw files of one `run.sh` into the Markdown tables of results/tables.md."""
import json
import re
import statistics
import sys
from pathlib import Path

LIBS = {"std": "std", "hemawire": "HemaWire", "sera": "Sera", "toonblood": "toon-blood"}
SETS = ["small"] + [f"{s}_{r}" for s in ("uniform", "mixed", "nested") for r in (10, 1000, 10000)]
OPERATIONS = [
    ("parse", "JSON text to `std.json.Value`", "json", ["std", "hemawire"]),
    ("write", "`std.json.Value` to JSON text", "json", ["std", "hemawire"]),
    ("decode", "JSON text to structs", "json", ["std", "sera", "hemawire"]),
    ("encode", "Structs to JSON text", "json", ["std", "sera", "hemawire"]),
    ("toonwrite", "`std.json.Value` to TOON text", "toon", ["toonblood", "hemawire"]),
    ("toonwriteonly", "TOON writer alone, on its own tree built beforehand (less work than the table above)", "toon",
     ["toonblood"]),
    ("toonread", "TOON text to `std.json.Value` (no equivalent to compare with)", "toon", ["hemawire"]),
    ("toondecode", "TOON text to structs (no equivalent to compare with)", "toon", ["hemawire"]),
    ("toonencode", "Structs to TOON text (no equivalent to compare with)", "toon", ["hemawire"]),
]


def duration(ns):
    if ns >= 1e6:
        return f"{ns / 1e6:.3g} ms" if ns < 1e8 else f"{ns / 1e6:.0f} ms"
    if ns >= 1e3:
        return f"{ns / 1e3:.3g} µs"
    return f"{ns:.0f} ns"


def memory(n):
    if n >= 1e6:
        return f"{n / 1e6:.1f} MB"
    if n >= 1e3:
        return f"{n / 1e3:.1f} kB"
    return f"{n:.0f} B"


def main(out):
    runs = [json.loads(p.read_text()) for p in sorted(out.glob("bench-*.json"))]
    assert runs, "no bench-*.json"
    stats = {}
    for run in runs:
        assert run["ok"], "a run failed"
        for bench in run["benchmarks"]:
            name = re.sub(r"^.*\.bench_", "", bench["name"])
            stats.setdefault(name, []).append(bench)
    assert all(len(v) == len(runs) for v in stats.values()), "a benchmark is missing from a run"

    sizes = {}
    verify = [line.split("\t") for line in (out / "verify.tsv").read_text().splitlines()]
    for row in verify[1:]:
        if len(row) == 4:
            sizes[row[0].replace("-", "_")] = {"json": int(row[1]), "toon": int(row[2]), "reader": row[3]}

    lines = ["# Tables", "", f"Written by `summarize.py` from {len(runs)} runs. Do not edit.", "",
             "## Encoded size", "", "| Set | JSON bytes | TOON bytes | TOON / JSON | `toon-blood` reader gives |",
             "| --- | ---: | ---: | ---: | --- |"]
    for s in SETS:
        v = sizes[s]
        lines.append(f"| `{s}` | {v['json']} | {v['toon']} | {v['toon'] / v['json']:.2f} | {v['reader']} |")

    used = set()
    for op, title, form, libs in OPERATIONS:
        lines += ["", f"## {title}", "",
                  "| Set | Library | Median | Lowest to highest | p95 | MB/s | Allocations | Heap | Peak RSS |",
                  "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |"]
        for s in SETS:
            for lib in libs:
                key = f"{op}_{s}__{lib}"
                if key not in stats:
                    continue
                used.add(key)
                each = [b["stats"] for b in stats[key]]
                medians = [x["median_ns_per_iter"] for x in each]
                median = statistics.median(medians)
                p95 = statistics.median(x["p95_ns_per_iter"] for x in each)
                allocs = statistics.median(x["allocs_per_iter"] for x in each)
                heap = statistics.median(x["heap_bytes_per_iter"] for x in each)
                rss = statistics.median(b["peak_rss_bytes"] for b in stats[key])
                speed = sizes[s][form] / median * 1e3
                lines.append(
                    f"| `{s}` | {LIBS[lib]} | {duration(median)} | {duration(min(medians))} to {duration(max(medians))}"
                    f" | {duration(p95)} | {speed:.3g} | {allocs:.0f} | {memory(heap)} | {memory(rss)} |")
    lines += ["", "## Steps of the tree path on `nested_10000`, each timed alone (a successful typed call no longer takes it)", "",
              "| Step | Median | Lowest to highest |", "| --- | ---: | ---: |"]
    for key, title in [("part_check_tree", "`hemawire.check_tree` on the tree"),
                       ("part_from_value", "`from_value`: the tree into structs"),
                       ("part_to_value", "`to_value`: structs into a tree"),
                       ("part_paths", "Building the field paths of one successful read, and nothing else")]:
        used.add(key)
        medians = [b["stats"]["median_ns_per_iter"] for b in stats[key]]
        lines.append(f"| {title} | {duration(statistics.median(medians))}"
                     f" | {duration(min(medians))} to {duration(max(medians))} |")
    assert used == set(stats), f"not in any table: {sorted(set(stats) - used)}"

    builds = {}
    for line in (out / "compile.tsv").read_text().splitlines()[1:]:
        program, cache, _, seconds, rss, size = line.split("\t")
        builds.setdefault((program, cache), []).append((float(seconds), int(rss) * 1024, int(size)))
    lines += ["", "## Release build of one struct read and written once", "",
              "| Program | Cache | Median s | Lowest to highest | Peak compiler RSS | Binary |",
              "| --- | --- | ---: | ---: | ---: | ---: |"]
    for (program, cache), each in builds.items():
        seconds = [x[0] for x in each]
        lines.append(
            f"| `{program}` | {cache} | {statistics.median(seconds):.2f} | {min(seconds):.2f} to {max(seconds):.2f}"
            f" | {memory(statistics.median(x[1] for x in each))} | {memory(each[-1][2])} |")
    print("\n".join(lines))


main(Path(sys.argv[1]))
