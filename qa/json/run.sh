#!/usr/bin/env bash
# J3: every JSONTestSuite `test_parsing` file through std.json alone, the JSON adapter and the tree
# policy. Fails when report.md would change. `--update` rewrites it. Run with Blood, Clang, Git and
# Node on PATH and network access.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

# `probe` is not a member of the repository workspace.
cp -R core json qa/json/probe package.lock "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "probe"]\n}\n' "$toolchain" > "$work/workspace.blood"
(cd "$work" && blood pkg fetch && blood build json_probe.main -o "$work/probe.bin")

qa/corpus/fetch.sh
node qa/json/report.mjs "$work/probe.bin" build/corpus/json "$work/report.md"
if [[ "${1:-}" == "--update" ]]; then
    cp "$work/report.md" qa/json/report.md
else
    diff -u qa/json/report.md "$work/report.md"
fi
