#!/usr/bin/env bash
# The boundary of the external format: it builds and passes with the core and nothing else, and an
# adapter is out of its reach. It is assembled outside the repository. Run with Blood and Clang on PATH.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' "$root/workspace.blood")

cp -R "$root/core" "$here" "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "custom_format"]\n}\n' "$toolchain" >"$work/workspace.blood"
cd "$work"

echo '== the format builds and passes with only the core present'
blood pkg lock
blood check --frozen
blood test custom_format --frozen
blood test custom_format --engine native --frozen

echo '== an adapter is not reachable from it'
cat >custom_format/reach.blood <<'BLOOD'
namespace custom_format

fn reach(text: str) -> std.json.Value from {} fails { hemawire.Error } {
    hemawire_json.decode_value(text)?
}
BLOOD
if out=$(blood check --frozen 2>&1); then
    echo 'FAIL: the format reached hemawire_json'
    exit 1
fi
if ! grep -qF 'hemawire_json' <<<"$out"; then
    echo 'FAIL: refused for another reason:'
    echo "$out"
    exit 1
fi
echo 'ok: hemawire_json is unknown here'
