#!/usr/bin/env bash
# Gate 02: the first end-to-end flow. Run from anywhere in the repository with Blood and Clang on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
# A throwaway workspace: the gate is not a member of the repository workspace.
# It is left in the temporary directory, where it can be inspected after a failure.
work=$(mktemp -d)
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core json toon package.lock "$work/"
cp -R qa/gates/smoke "$work/smoke"
mkdir -p "$work/examples"
cp -R examples/fixtures "$work/examples/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "smoke"]\n}\n' "$toolchain" > "$work/workspace.blood"

cd "$work"
blood pkg fetch
blood check
blood build smoke_gate.main -o smoke.bin
./smoke.bin > transcript.txt || { cat transcript.txt; exit 1; }
cat transcript.txt
diff transcript.txt smoke/expected-output.txt
# The same program on the VM.
blood run smoke_gate.main | diff - smoke/expected-output.txt
echo "gate 02 passed"
