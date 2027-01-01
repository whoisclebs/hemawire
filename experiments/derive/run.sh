#!/usr/bin/env bash
# Both D0 cases. Needs Blood 0.0.30 on PATH; run from anywhere.
set -euo pipefail
cd "$(dirname "$0")"

echo '== positive: a second package derives the trait'
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --engine native --frozen

echo '== negative: each invalid file must be refused with its own message'
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -r workspace.blood package.lock model consumer "$work/"

expect() {
    cp "invalid/$1.blood.in" "$work/consumer/invalid.blood"
    if out=$(cd "$work" && blood check --frozen 2>&1); then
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

expect unknown-key 'unknown attribute key renmae'
expect wrong-type 'attribute key `rename` expects `str`, got `int`'
expect empty-rename 'rename must not be empty'
expect duplicate-name 'two fields use the wire name `id`'
expect generic '`derive_model.Model` does not support generic types'
expect unsupported-field 'no impl of `derive_model.Model` for `f64`'
