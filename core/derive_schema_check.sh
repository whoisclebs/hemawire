#!/usr/bin/env bash
# Derive from a second and a third package, then require each refused schema to fail to compile.
# The packages are assembled outside the repository, so the root workspace stays unchanged.
set -euo pipefail

core=$(cd "$(dirname "$0")" && pwd)
fixtures="$core/derive_schema_fixtures"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

mkdir -p "$work/core" "$work/probe" "$work/consumer"
cp "$core"/*.blood "$work/core/"
cp "$fixtures/probe.package.in" "$work/probe/package.blood"
cp "$fixtures/probe.blood.in" "$work/probe/probe.blood"
cp "$fixtures/consumer.package.in" "$work/consumer/package.blood"
cp "$fixtures/accepted.blood.in" "$work/consumer/accepted_tests.blood"
printf 'Workspace {\n    toolchain: "0.0.30"\n    members: ["core", "probe", "consumer"]\n}\n' >"$work/workspace.blood"
cd "$work"

echo '== accepted schemas'
blood pkg lock
blood test consumer --frozen

echo '== refused schemas'
expect() {
    cp "$fixtures/$1.refused.in" consumer/invalid.blood
    if out=$(blood check --frozen 2>&1); then
        echo "FAIL $1: compiled"
        exit 1
    fi
    if ! grep -qF -- "$2" <<<"$out"; then
        echo "FAIL $1: expected '$2', got:"
        echo "$out"
        exit 1
    fi
    echo "ok $1: $2"
}

expect duplicate-rename 'fields `first` and `second` use the external name `id`'
expect rename-over-field 'fields `other` and `id` use the external name `id`'
expect empty-rename 'rename must not be empty'
expect unknown-key 'unknown attribute key renmae'
expect wrong-type 'attribute key `rename` expects `str`, got `int`'
expect generic '`schema_probe.Probe` does not support generic types'
expect enum '`schema_probe.Probe` supports only structs with named fields'
expect nested-option '`Option<Option<T>>` is ambiguous on the wire'
expect nested-option-in-list '`Option<Option<T>>` is ambiguous on the wire'
