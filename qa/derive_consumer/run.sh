#!/usr/bin/env bash
# Gate D2: consumer packages that only derive, then schemas that must fail to compile.
# They are assembled outside the repository, so the root workspace stays unchanged.
# Run with Blood on PATH, and Clang for the native test.
set -euo pipefail

gate=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$gate/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' "$root/workspace.blood")

cp -R "$root/core" "$gate/catalog" "$gate/consumer" "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "catalog", "consumer"]\n}\n' "$toolchain" >"$work/workspace.blood"
cd "$work"

echo '== a consumer derives Order and uses both directions'
blood pkg lock
blood check --frozen
blood test consumer --frozen
blood test consumer --engine native --frozen

echo '== unsupported fields are refused by name'
expect() {
    cp "$gate/invalid/$1.blood.in" consumer/invalid.blood
    if out=$(blood check --frozen 2>&1); then
        echo "FAIL $1: compiled"
        exit 1
    fi
    local message="field \`$2\` of \`derive_consumer.Invalid\` has a type without a \`hemawire.Model\` impl"
    if ! grep -qF -- "$message" <<<"$out"; then
        echo "FAIL $1: expected '$message', got:"
        echo "$out"
        exit 1
    fi
    echo "ok $1: $message"
}

expect unsupported-scalar quantity
expect unsupported-in-list counts
expect unsupported-in-option pair
expect unsupported-map-key by_id
expect unsupported-struct plain
