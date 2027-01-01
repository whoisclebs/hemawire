#!/usr/bin/env bash
# Gate D4: a consumer of both adapters uses nested models, unit enums and ordered maps. Then each
# schema in invalid/ must fail to compile, for the expected reason. The packages are assembled
# outside the repository, so the root workspace stays unchanged.
# Run from anywhere in the repository with Blood on PATH, and Clang for the native test.
set -euo pipefail

gate=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$gate/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' "$root/workspace.blood")

cp -R "$root/core" "$root/json" "$root/toon" "$root/package.lock" "$gate/consumer" "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "consumer"]\n}\n' "$toolchain" >"$work/workspace.blood"
cd "$work"

echo '== valid models from another package'
blood pkg fetch
blood check
blood test consumer
blood test consumer --engine native

echo '== refused schemas'
expect() {
    { printf 'namespace diagnostics_consumer\n\n'; cat "$gate/invalid/$1.blood.in"; } >consumer/invalid.blood
    if out=$(blood check --format=compact 2>&1); then
        echo "FAIL $1: compiled"
        exit 1
    fi
    if ! grep -qF -- "$2" <<<"$out" || ! grep -qF -- "$3" <<<"$out"; then
        echo "FAIL $1: expected '$2' with '$3', got:"
        echo "$out"
        exit 1
    fi
    echo "ok $1: $2"
}

# The second argument is the compiler stage and category, the third the reason.
refused='[expand] rejected derive_attr'
expect variant-with-payload "$refused" 'variant `Paid` of `diagnostics_consumer.Invalid` carries data'
expect variant-with-fields "$refused" 'variant `Paid` of `diagnostics_consumer.Invalid` carries data'
expect generic-enum "$refused" '`hemawire.Model` does not support generic types'
expect empty-enum '[load] rejected unsupported_type' 'must declare at least one variant'
expect duplicate-variant-name "$refused" 'variants `Open` and `Paid` use the external name `Open`'
expect alias-over-variant "$refused" 'variants `Open` and `Paid` use the external name `Open`'
expect alias-repeats-variant "$refused" 'alias of `Open` repeats its external name `Open`'
expect empty-variant-rename "$refused" 'rename must not be empty'
expect empty-variant-alias "$refused" 'alias must not be empty'
expect skip-variant "$refused" 'variant `Open` accepts only `rename` and `alias`'
expect omit-none-variant "$refused" 'variant `Open` accepts only `rename` and `alias`'
expect rename-all-variant-collision "$refused" 'variants `InReview` and `Paid` use the external name `in-review`'
expect rename-all-on-variant "$refused" '`rename_all` goes on the enum, not on the variant `Open`'
expect unknown-variant-attribute "$refused" 'unknown attribute key renmae'
expect enum-without-model "$refused" 'field `state` of `diagnostics_consumer.Invalid` has a type without a `hemawire.Model` impl'
expect integer-map-key "$refused" 'field `stock` of `diagnostics_consumer.Invalid` has a type without a `hemawire.Model` impl'
