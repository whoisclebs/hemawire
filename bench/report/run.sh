#!/usr/bin/env bash
# The J5 comparison. Run from anywhere in the repository with Blood 0.0.30, Clang, Python 3, Git and network access.
#   bench/report/run.sh [OUT_DIR]   records to OUT_DIR (default bench/report/out)
# RUNS (default 5) repeats the whole set, SAMPLES (default 15) is per benchmark, BUILDS (default 3) per build time.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
out=$(realpath -m "${1:-$root/bench/report/out}")
mkdir -p "$out"
cd "$root"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core json toon package.lock "$work/"
cp -R bench/datasets "$work/datasets"
cp -R bench/report "$work/report"
rm -rf "$work/datasets/out" "$work/report/out" "$work/report/results"
cp bench/datasets/generate.blood "$work/report/datasets.blood"
sed -i 's/^namespace hemawire_datasets$/namespace hemawire_report/' "$work/report/datasets.blood"
apps="empty std_json hemawire_json hemawire_toon sera_json"
members='"core", "json", "toon", "report"'
for app in $apps; do members="$members, \"report/compile/$app\""; done
printf 'Workspace {\n    toolchain: "%s"\n    members: [%s]\n}\n' "$toolchain" "$members" >"$work/workspace.blood"
# The committed lock pins Sera by content; without it `pkg fetch` would resolve it again.
if [[ -f bench/report/package.lock ]]; then cp bench/report/package.lock "$work/package.lock"; fi

# env.sh asks git for the commit, so it runs in the repository.
{
    bench/datasets/env.sh
    echo "virtualization: $(lscpu | sed -n 's/^Hypervisor vendor: *//p')"
    echo "load average at start: $(cut -d' ' -f1-3 /proc/loadavg)"
    echo "runs: ${RUNS:-5}, samples: ${SAMPLES:-15}, builds: ${BUILDS:-3}, seed: 20270101"
} >"$out/env.txt"

# The X1 files, written and checksummed by their own workspace, for verify.blood to compare with.
(
    cd "$work/datasets"
    blood run --release hemawire_datasets.main --frozen >/dev/null
    cd out && sha256sum -c --quiet ../checksums.sha256
)

cd "$work"
blood pkg fetch
blood check --frozen
cp package.lock "$out/package.lock"
blood run --release hemawire_report.main --frozen -- "$work/datasets/out" >"$out/verify.tsv"
for run in $(seq 1 "${RUNS:-5}"); do
    blood --json bench --samples "${SAMPLES:-15}" --frozen report >"$out/bench-$run.json"
    echo "run $run done"
done
python3 -I report/compile/measure.py "${BUILDS:-3}" "$out/compile.tsv" $apps
echo "load average at end: $(cut -d' ' -f1-3 /proc/loadavg)" >>"$out/env.txt"
python3 -I report/summarize.py "$out" >"$out/tables.md"
cat "$out/env.txt" "$out/verify.tsv"
